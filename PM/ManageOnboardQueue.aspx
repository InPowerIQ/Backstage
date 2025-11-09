<%@ Page Language="VB" AutoEventWireup="false" CodeFile="ManageOnboardQueue.aspx.vb"
    Inherits="PM_ManageOnboardQueue" %>

<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .expandedClm
        {
            background: #FFFFE0 !important;
        }
        
        .rowselectClm
        {
            background: #CCE5FF !important;
        }
        
        div.RadComboBoxDropDown .rcbCheckBox, div.RadComboBoxDropDown .rcbCheckAllItemsCheckBox {
            vertical-align: middle;
            float: left;
            margin: 0;
            padding: 0 5px 0 10px;
            line-height: 14px;
        }
        
        div.rcbCheckAllItems, div.rcbCheckAllItemsHovered {
            text-indent: 10px !important;
        }        
        
        .RadComboBoxDropDown .rcbItem > label, .RadComboBoxDropDown .rcbHovered > label, .RadComboBoxDropDown .rcbDisabled > label, .RadComboBoxDropDown .rcbLoading > label, .RadComboBoxDropDown .rcbCheckAllItems > label, .RadComboBoxDropDown .rcbCheckAllItemsHovered > label 
        {
            text-indent: 10px !important;           
        }
        
        .RadComboBoxDropDown_WebBlue .rcbCheckAllItems
        {
            background-image: none !important;
            background-color: White !important;;
            color:Black !important;;            
        }
        
    </style>
</head>
<body>
    <form id="frmManageOnboardTxn" runat="server">
    <telerik:RadScriptManager ID="rsmManageOnboardTxn" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpMngOnbQueue" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadScriptBlock ID="rsbMngOnbQueue" runat="server">
        <script type="text/javascript" language="javascript">
            var alertFlag = "YES";
            var startTime = "";
            var selectedProviderIDs = "";
            var selectedTrainerIDs = "";         

            // Redirect to WelcomeScreen.aspx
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

            function rcb_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if ((args.get_domEvent().keyCode == "9") || (args.get_domEvent().keyCode == "13")) {
                        sender.set_value(sender.get_highlightedItem().get_value());
                    }
                }
            }

            function rcb_OnClientItemsRequested(sender, args) {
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

            function rcbEntity_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    clearRecords();
                    selectedProviderIDs = "";
                    selectedTrainerIDs = "";
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                    var trHCInfo = document.getElementById("<%= trHCInfo.ClientID %>");
                    var trProv = document.getElementById("<%= trProv.ClientID %>");
                    var trTrainer = document.getElementById("<%= trTrainer.ClientID %>");
                    var trCarrier = document.getElementById("<%= trCarrier.ClientID %>");

                    if (sender.get_value() == "SCHOOL") {
                        trHCInfo.style.display = "none";
                        trProv.style.display = "none";
                        trTrainer.style.display = "none";
                        trCarrier.style.display = "none";
                    }
                    else if (sender.get_value() == "FACILITY") {
                        trHCInfo.style.display = "";
                        trProv.style.display = "none";
                        trTrainer.style.display = "none";
                        trCarrier.style.display = "none";
                    }
                    else if (sender.get_value() == "PROVIDER") {
                        trHCInfo.style.display = "none";
                        trProv.style.display = "";
                        trTrainer.style.display = "none";
                        trCarrier.style.display = "none";
                    }
                    else if (sender.get_value() == "TRAINER") {
                        trHCInfo.style.display = "none";
                        trProv.style.display = "none";
                        trTrainer.style.display = "";
                        trCarrier.style.display = "none";
                    }
                    else if (sender.get_value() == "PROV_FACILITY") {
                        trHCInfo.style.display = "";
                        trProv.style.display = "";
                        trTrainer.style.display = "none";
                        trCarrier.style.display = "none";
                    }
                    else if (sender.get_value() == "CARRIER_SCHOOL") {
                        trHCInfo.style.display = "none";
                        trProv.style.display = "none";
                        trTrainer.style.display = "none";
                        trCarrier.style.display = "";
                    }
                    else if (sender.get_value() == "TRAINER_FACILITY") {
                        trHCInfo.style.display = "";
                        trProv.style.display = "none";
                        trTrainer.style.display = "";
                        trCarrier.style.display = "none";
                    }
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                }
            }

            function rcbEntity_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                    clearRecords();
                    selectedProviderIDs = "";
                    selectedTrainerIDs = "";
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                }
            }

            function rcbGroup_OnClientItemsRequesting(sender, args) {
                sender.trackChanges();
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["grpUniversity"] = "Y";
                args.get_context()["Corporate"] = "N";
                args.get_context()["additionalWhere"] = "";
            }

            function rcbGroup_SelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbGrpName.ClientID%>").set_value(args.get_item().get_attributes().getAttribute("name"));
                    $find("<%= rcbEntity.ClientID%>").set_text("");
                    $find("<%= rcbEntity.ClientID%>").set_value("");
                    $find("<%= rcbEntity.ClientID %>").get_items().clear();
                    $find("<%= rcbEntity.ClientID %>").clearSelection;
                    $find("<%= rcbProvider.ClientID %>").set_text("");
                    $find("<%= rcbProvider.ClientID %>").set_value("");
                    $find("<%= rcbProvider.ClientID %>").get_items().clear();
                    $find("<%= rcbProvider.ClientID %>").clearSelection;
                    $find("<%= rcbTrainer.ClientID %>").set_text("");
                    $find("<%= rcbTrainer.ClientID %>").set_value("");
                    $find("<%= rcbTrainer.ClientID %>").get_items().clear();
                    $find("<%= rcbTrainer.ClientID %>").clearSelection;
                    $find("<%= rcbHealthCenter.ClientID %>").set_text("");
                    $find("<%= rcbHealthCenter.ClientID %>").set_value("");
                    $find("<%= rcbHealthCenter.ClientID %>").get_items().clear;
                    $find("<%= rcbHealthCenter.ClientID %>").clearSelection;
                    $find("<%= rtbHealthCenter.ClientID %>").set_value("");
                    $find("<%= rcbProcess.ClientID %>").set_text("");
                    $find("<%= rcbProcess.ClientID %>").set_value("");
                    $find("<%= rcbProcess.ClientID %>").get_items().clear;
                    $find("<%= rcbProcess.ClientID %>").clearSelection;
                    $find("<%= rcbTask.ClientID %>").set_text("");
                    $find("<%= rcbTask.ClientID %>").set_value("");
                    $find("<%= rcbTask.ClientID %>").get_items().clear;
                    $find("<%= rcbTask.ClientID %>").clearSelection;
                    $find("<%= rcbCarrier.ClientID %>").set_text("");
                    $find("<%= rcbCarrier.ClientID %>").set_value("");
                    $find("<%= rcbCarrier.ClientID %>").get_items().clear;
                    $find("<%= rcbCarrier.ClientID %>").clearSelection;
                    $find("<%= rtbCarrierDesc.ClientID %>").set_value("");
                    document.getElementById("cbOverrideRuleProc").checked = false;
                    document.getElementById("cbOverrideRuleTsk").checked = false;
                    document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = true;
                    document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = true;
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                    selectedProviderIDs = "";
                    selectedTrainerIDs = "";
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                }
            }

            function rcbGroup_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbGrpName.ClientID%>").set_value("");
                    $find("<%= rcbEntity.ClientID%>").set_text("");
                    $find("<%= rcbEntity.ClientID%>").set_value("");
                    $find("<%= rcbEntity.ClientID %>").get_items().clear();
                    $find("<%= rcbEntity.ClientID %>").clearSelection;
                    $find("<%= rcbProvider.ClientID %>").set_text("");
                    $find("<%= rcbProvider.ClientID %>").set_value("");
                    $find("<%= rcbProvider.ClientID %>").get_items().clear();
                    $find("<%= rcbProvider.ClientID %>").clearSelection;
                    $find("<%= rcbTrainer.ClientID %>").set_text("");
                    $find("<%= rcbTrainer.ClientID %>").set_value("");
                    $find("<%= rcbTrainer.ClientID %>").get_items().clear();
                    $find("<%= rcbTrainer.ClientID %>").clearSelection;
                    $find("<%= rcbHealthCenter.ClientID %>").set_text("");
                    $find("<%= rcbHealthCenter.ClientID %>").set_value("");
                    $find("<%= rcbHealthCenter.ClientID %>").get_items().clear;
                    $find("<%= rcbHealthCenter.ClientID %>").clearSelection;
                    $find("<%= rtbHealthCenter.ClientID %>").set_value("");
                    $find("<%= rcbProcess.ClientID %>").set_text("");
                    $find("<%= rcbProcess.ClientID %>").set_value("");
                    $find("<%= rcbProcess.ClientID %>").get_items().clear;
                    $find("<%= rcbProcess.ClientID %>").clearSelection;
                    $find("<%= rcbTask.ClientID %>").set_text("");
                    $find("<%= rcbTask.ClientID %>").set_value("");
                    $find("<%= rcbTask.ClientID %>").get_items().clear;
                    $find("<%= rcbTask.ClientID %>").clearSelection;
                    $find("<%= rcbCarrier.ClientID %>").set_text("");
                    $find("<%= rcbCarrier.ClientID %>").set_value("");
                    $find("<%= rcbCarrier.ClientID %>").get_items().clear;
                    $find("<%= rcbCarrier.ClientID %>").clearSelection;
                    $find("<%= rtbCarrierDesc.ClientID%>").set_value("");
                    document.getElementById("cbOverrideRuleProc").checked = false;
                    document.getElementById("cbOverrideRuleTsk").checked = false;
                    document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = true;
                    document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = true;
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                    selectedProviderIDs = "";
                    selectedTrainerIDs = "";
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                }
            }

            function rcbHealthCenter_OnClientDropDownOpening(sender, args) {
                if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                    return false;
                }
                else
                    sender.requestItems();
            }

            function rcbHealthCenter_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    $find("<%= rtbHealthCenter.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("hc_name"));
                    $find("<%= rcbProvider.ClientID %>").set_text("");
                    $find("<%= rcbProvider.ClientID %>").set_value("");
                    $find("<%= rcbProvider.ClientID %>").get_items().clear();
                    $find("<%= rcbProvider.ClientID %>").clearSelection;
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                    selectedProviderIDs = "";
                    selectedTrainerIDs = "";
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                }
            }

            function rcbHealthCenter_OnClientItemsRequesting(sender, args) {
                args.get_context()["grp_id"] = $find("<%= rcbGroup.ClientID %>").get_value();
                args.get_context()["entity_type"] = $find("<%= rcbEntity.ClientID %>").get_value();
            }

            function rcbHealthCenter_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbHealthCenter.ClientID %>").set_value("");
                    $find("<%= rcbProvider.ClientID %>").set_text("");
                    $find("<%= rcbProvider.ClientID %>").set_value("");
                    $find("<%= rcbProvider.ClientID %>").get_items().clear();
                    $find("<%= rcbProvider.ClientID %>").clearSelection;
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                    selectedProviderIDs = "";
                    selectedTrainerIDs = "";
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                }
            }

            function rcbProvider_OnClientDropDownOpening(sender, args) {
                if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                    return false;
                }
                if ($find("<%= rcbEntity.ClientID %>").get_value() == "PROV_FACILITY" && $find("<%= rcbHealthCenter.ClientID %>").get_value() == "") {
                    alert("Please select Facility");
                    args.set_cancel(true);
                    return false;
                }
                sender.requestItems();
            }

            function rcbProvider_OnClientItemsRequesting(sender, args) {
                args.get_context()["grp_id"] = $find("<%= rcbGroup.ClientID %>").get_value();
                if ($find("<%= rcbEntity.ClientID %>").get_value() == "PROV_FACILITY")
                    args.get_context()["hc_id"] = $find("<%= rcbHealthCenter.ClientID %>").get_value();
                else
                    args.get_context()["hc_id"] = "";
            }

            function rcbProvider_OnClientItemsRequested(sender, args) {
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
                if (selectedProviderIDs != "") {
                    var ProviderIDcount = selectedProviderIDs.split("|").length;
                    if (sender.get_items().get_count() != 0) {
                        for (i = 0; i < sender.get_items().get_count(); i++) {
                            for (j = 0; j < ProviderIDcount; j++) {
                                if (sender.get_items().getItem(i).get_value() == selectedProviderIDs.split("|")[j])
                                    sender.get_items().getItem(i).set_checked(true);
                            }
                        }
                    }
                }
            }

            function rcbProvider_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                }
            }

            function rcbProvider_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                }
            }

            function rcbProvider_OnClientCheckAllChecked(sender, args) {
                var selProviderIDs = "";                
                selectedProviderIDs = "";                
                if (sender.get_checkedItems().length > 0) {
                    for (var item = 0; item < sender.get_checkedItems().length; item++) {
                        if (selProviderIDs == "") {
                            selProviderIDs = sender.get_checkedItems()[item].get_value();                            
                        }
                        else {
                            selProviderIDs = selProviderIDs + "|" + sender.get_checkedItems()[item].get_value();                            
                        }
                    }
                    selectedProviderIDs = selProviderIDs; 
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "All Providers Selected"                   
                }
                else {
                    selectedProviderIDs = "";
                    document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                }
            }

            function rcbProvider_OnClientItemChecked(sender, args) {
                var selProviderIDs = "";
                selectedProviderIDs = "";
                var selProviderText = "";
                for (var item = 0; item < sender.get_checkedItems().length; item++) {
                    if (selProviderIDs == "") {
                        selProviderIDs = sender.get_checkedItems()[item].get_value();
                        selProviderText = (item + 1) + "." + sender.get_checkedItems()[item].get_text();
                    }
                    else {
                        selProviderIDs = selProviderIDs + '|' + sender.get_checkedItems()[item].get_value();
                        selProviderText = " " + selProviderText + " " + (item + 1) + "." + sender.get_checkedItems()[item].get_text();
                    }
                }
                selectedProviderIDs = selProviderIDs;
                document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = selProviderText;
            }

            function rcbTrainer_OnClientDropDownOpening(sender, args) {
                if ($find("<%= rcbGroup.ClientID %>").get_value() == "") {
                    alert("Please select Group");
                    args.set_cancel(true);
                    return false;
                }
                if ($find("<%= rcbEntity.ClientID %>").get_value() == "TRAINER_FACILITY" && $find("<%= rcbHealthCenter.ClientID %>").get_value() == "") {
                    alert("Please select Facility");
                    args.set_cancel(true);
                    return false;
                }
                sender.requestItems();
            }

            function rcbTrainer_OnClientItemsRequesting(sender, args) {
                args.get_context()["grp_id"] = $find("<%= rcbGroup.ClientID %>").get_value();
            }

            function rcbTrainer_OnClientItemsRequested(sender, args) {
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
                if (selectedTrainerIDs != "") {
                    var TrainerIDcount = selectedTrainerIDs.split("|").length;
                    if (sender.get_items().get_count() != 0) {
                        for (i = 0; i < sender.get_items().get_count(); i++) {
                            for (j = 0; j < TrainerIDcount; j++) {
                                if (sender.get_items().getItem(i).get_value() == selectedTrainerIDs.split("|")[j])
                                    sender.get_items().getItem(i).set_checked(true);
                            }
                        }
                    }
                }
            }

            function rcbTrainer_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                }
            }

            function rcbTrainer_OnClientCheckAllChecked(sender, args) {
                var selTrainerIDs = "";                
                selectedTrainerIDs = "";
                if (sender.get_checkedItems().length > 0) {
                    for (var item = 0; item < sender.get_checkedItems().length; item++) {
                        if (selTrainerIDs == "") {
                            selTrainerIDs = sender.get_checkedItems()[item].get_value();
                        }
                        else {
                            selTrainerIDs = selTrainerIDs + "|" + sender.get_checkedItems()[item].get_value();
                        }
                    }
                    selectedTrainerIDs = selTrainerIDs;    
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "All Trainers Selected"                
                }
                else {
                    selectedTrainerIDs = "";
                    document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                }
            }

            function rcbTrainer_OnClientItemChecked(sender, args) {
                var selTrainerIDs = "";
                selectedTrainerIDs = "";
                var selTrainerText = "";
                for (var item = 0; item < sender.get_checkedItems().length; item++) {
                    if (selTrainerIDs == "") {
                        selTrainerIDs = sender.get_checkedItems()[item].get_value();
                        selTrainerText = (item + 1) + "." + sender.get_checkedItems()[item].get_text();
                    }
                    else {
                        selTrainerIDs = selTrainerIDs + '|' + sender.get_checkedItems()[item].get_value();
                        selTrainerText = " " + selTrainerText + " " + (item + 1) + "." + sender.get_checkedItems()[item].get_text();
                    }
                }
                selectedTrainerIDs = selTrainerIDs;
                document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = selTrainerText;
            }

            function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_selectedItem() != null) {
                    $find("<%= rtbCarrierDesc.ClientID %>").set_value(sender.get_selectedItem().get_attributes().getAttribute("wf_carr_name"));
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                }
            }

            function rcbCarrier_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() == "") {
                    $find("<%= rtbCarrierDesc.ClientID %>").set_value("");
                    document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                }
            }

            function rbCreateQueue_OnClientClicking(sender, args) {
                var Entity = $find("<%= rcbEntity.ClientID %>").get_value();
                var Group = $find("<%= rcbGroup.ClientID %>").get_value();
                var Facility = $find("<%= rcbHealthCenter.ClientID %>").get_value();
                var Provider = selectedProviderIDs;
                var Trainer = selectedTrainerIDs;
                var Carrier = $find("<%= rcbCarrier.ClientID %>").get_value();

                var rfvEntity = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvEntity"));
                var rfvGroup = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvGroup"));
                var rfvHCName = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvHCName"));
                var rfvProv = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvProv"));
                var rfvTrainer = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvTrainer"));
                var rfvCarrier = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvCarrier"));
                ValidatorEnable(rfvEntity, true);
                ValidatorEnable(rfvGroup, true);
                ValidatorEnable(rfvHCName, true);
                ValidatorEnable(rfvProv, true);
                ValidatorEnable(rfvTrainer, true);
                ValidatorEnable(rfvCarrier, true);

                if (Entity != "") {
                    if (Entity == "SCHOOL") {
                        if (Group != "") {
                            ValidatorEnable(rfvGroup, false);
                        }
                        else
                            args.set_cancel(true);
                    }
                    else if (Entity == "FACILITY") {
                        if (Group != "" && Facility != "") {
                            ValidatorEnable(rfvGroup, false);
                            ValidatorEnable(rfvHCName, false);
                        }
                        else
                            args.set_cancel(true);
                    }
                    else if (Entity == "PROVIDER") {
                        if (Group != "" && Provider != "") {
                            ValidatorEnable(rfvGroup, false);
                            ValidatorEnable(rfvProv, false);
                        }
                        else
                            args.set_cancel(true);
                    }
                    else if (Entity == "TRAINER") {
                        if (Group != "" && Trainer != "") {
                            ValidatorEnable(rfvGroup, false);
                            ValidatorEnable(rfvTrainer, false);
                        }
                        else
                            args.set_cancel(true);
                    }
                    else if (Entity == "PROV_FACILITY") {
                        if (Group != "" && Facility != "" && Provider != "") {
                            ValidatorEnable(rfvGroup, false);
                            ValidatorEnable(rfvHCName, false);
                            ValidatorEnable(rfvProv, false);
                        }
                        else
                            args.set_cancel(true);
                    }
                    else if (Entity == "CARRIER_SCHOOL") {
                        if (Group != "" && Carrier != "") {
                            ValidatorEnable(rfvGroup, false);
                            ValidatorEnable(rfvCarrier, false);
                        }
                        else
                            args.set_cancel(true);
                    }
                    else if (Entity == "TRAINER_FACILITY") {
                        if (Group != "" && Facility != "" && Trainer != "") {
                            ValidatorEnable(rfvGroup, false);
                            ValidatorEnable(rfvHCName, false);
                            ValidatorEnable(rfvTrainer, false);
                        }
                        else
                            args.set_cancel(true);
                    }
                }
                else {
                    ValidatorEnable(rfvEntity, true);
                    args.set_cancel(true);
                }
            }

            function rbCreateQueue_OnClientClicked(sender, args) {
                var rfvEntity = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvEntity"));
                var rfvGroup = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvGroup"));
                var rfvHCName = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvHCName"));
                var rfvProv = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvProv"));
                var rfvTrainer = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvTrainer"));
                var rfvCarrier = document.getElementById($find("<%= rbCreateQueue.ClientID%>").get_id().replace("rbCreateQueue", "rfvCarrier"));
                ValidatorEnable(rfvEntity, false);
                ValidatorEnable(rfvGroup, false);
                ValidatorEnable(rfvHCName, false);
                ValidatorEnable(rfvProv, false);
                ValidatorEnable(rfvTrainer, false);
                ValidatorEnable(rfvCarrier, false);
                var prov_ovride_flag = "N", task_ovride_flag = "N";
                if(document.getElementById("<%= cbOverrideRuleProc.ClientID %>").checked) {
                    prov_ovride_flag = "Y";
                }

                if(document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").checked) {
                    task_ovride_flag = "Y";
                }
                $find("<%= ralpMngOnbQueue.ClientID  %>").show("<%= tblMainMngOnbQueue.ClientID %>");
                PageMethods.CreateQueue($find("<%= rcbEntity.ClientID %>").get_value(), $find("<%= rcbGroup.ClientID %>").get_value(), $find("<%= rcbHealthCenter.ClientID %>").get_value(),
                    selectedProviderIDs, selectedTrainerIDs, $find("<%= rcbCarrier.ClientID %>").get_value(), $find("<%= rcbProcess.ClientID %>").get_value(), $find("<%= rcbTask.ClientID %>").get_value(),
                    prov_ovride_flag, task_ovride_flag, CreateQueueSuccess, CreateQueueFailure);
            }

            function CreateQueueSuccess(result) {
                if (result.split("|")[0] == "SUCCESS") {
                    if (result.split("|")[1] == 0) {
                        $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                        alert("No Process Transaction(s) created");
                    }
                    else {
                        $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                        alert(result.split("|")[1] + " Process Transaction(s) created successfully and it is highlighted.");
                    }

                    document.getElementById("<%= tblList.ClientID %>").style.display = "";
                    document.getElementById("<%= lblTask.ClientID %>").style.display = "none";
                    $find("<%= rgOnboardTask.ClientID %>").get_element().style.display = "none";

                    startTime = result.split("|")[2];                    
                    $find("<%= ralpMngOnbQueue.ClientID  %>").show("<%= tblMainMngOnbQueue.ClientID %>");
                    PageMethods.GetOnboardProcess($find("<%= rcbEntity.ClientID %>").get_value(), $find("<%= rcbGroup.ClientID %>").get_value()
                                                , $find("<%= rcbHealthCenter.ClientID %>").get_value(), selectedProviderIDs
                                                , selectedTrainerIDs, $find("<%= rcbCarrier.ClientID %>").get_value()
                                                , startTime, GetOnboardProcessSuccess, GetOnboardProcessFailure);
                }
                else {
                    $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                    startTime = "";
                    alert(result.split("|")[1]);
                }
            }

            function GetOnboardProcessSuccess(result) {
                var rgOnboardProcess = $find("<%= rgOnboardProcess.ClientID%>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgOnboardProcess.set_virtualItemCount(result[0].RowCount);
                        rgOnboardProcess.set_dataSource(result);
                        rgOnboardProcess.dataBind();
                        rgOnboardProcess.clearSelectedItems();
                        rgOnboardProcess_OnGridCreated($find("<%= rgOnboardProcess.ClientID%>"), '');
                        $find("<%= rgOnboardProcess.ClientID %>").get_masterTableView().hideColumn(3);
                        if (rgOnboardProcess.get_selectedItems().length == 0)
                            rgOnboardProcess.selectItem(rgOnboardProcess.get_dataItems()[0].get_element());

                        if ($find("<%= rcbEntity.ClientID %>").get_value() == "PROVIDER" || $find("<%= rcbEntity.ClientID %>").get_value() == "PROV_FACILITY") {
                            $find("<%= rgOnboardProcess.ClientID %>").get_masterTableView().showColumn(3);
                            $find("rgOnboardProcess").get_masterTableView().get_columns()[3].get_element().innerHTML = "Provider"
                        }
                        else if ($find("<%= rcbEntity.ClientID %>").get_value() == "TRAINER" || $find("<%= rcbEntity.ClientID %>").get_value() == "TRAINER_FACILITY") {
                            $find("<%= rgOnboardProcess.ClientID %>").get_masterTableView().showColumn(3);
                            $find("rgOnboardProcess").get_masterTableView().get_columns()[3].get_element().innerHTML = "Trainer"
                        }

                        var ExpandColumn = rgOnboardProcess.getColumnByUniqueName("Expand");
                        var CollapseColumn = rgOnboardProcess.getColumnByUniqueName("Collapse");
                        rgOnboardProcess.hideColumn(CollapseColumn.get_element().cellIndex);
                        rgOnboardProcess.showColumn(ExpandColumn.get_element().cellIndex);                        
                    }
                    else {
                        $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                        alert(result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    BindEmptyOnboardProcess();
                }
                $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
            }

            function GetOnboardProcessFailure(result) {
                $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                alert(result.get_message());
            }

            function CreateQueueFailure(result) {
                $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                alert(result.get_message());
            }

            function clearRecords() {
                $find("<%= rcbHealthCenter.ClientID %>").set_text("");
                $find("<%= rcbHealthCenter.ClientID %>").set_value("");
                $find("<%= rcbHealthCenter.ClientID %>").clearSelection;
                $find("<%= rcbHealthCenter.ClientID %>").clearItems();
                $find("<%= rtbHealthCenter.ClientID %>").set_value("");
                $find("<%= rcbProvider.ClientID %>").set_text("");
                $find("<%= rcbProvider.ClientID %>").set_value("");
                $find("<%= rcbProvider.ClientID %>").clearSelection;
                $find("<%= rcbProvider.ClientID %>").clearItems();
                $find("<%= rcbTrainer.ClientID %>").set_text("");
                $find("<%= rcbTrainer.ClientID %>").set_value("");
                $find("<%= rcbTrainer.ClientID %>").clearSelection;
                $find("<%= rcbTrainer.ClientID %>").clearItems();
                $find("<%= rcbCarrier.ClientID %>").set_text("");
                $find("<%= rcbCarrier.ClientID %>").set_value("");
                $find("<%= rcbCarrier.ClientID %>").clearSelection;
                $find("<%= rcbCarrier.ClientID %>").clearItems();
                $find("<%= rtbCarrierDesc.ClientID %>").set_value("");
                $find("<%= rcbProcess.ClientID %>").set_text("");
                $find("<%= rcbProcess.ClientID %>").set_value("");
                $find("<%= rcbProcess.ClientID %>").clearSelection;
                $find("<%= rcbProcess.ClientID %>").clearItems();
                $find("<%= rcbProcess.ClientID %>").set_emptyMessage("All Process");
                $find("<%= rcbTask.ClientID %>").set_text("");
                $find("<%= rcbTask.ClientID %>").set_value("");
                $find("<%= rcbTask.ClientID %>").clearSelection;
                $find("<%= rcbTask.ClientID %>").clearItems();
                $find("<%= rcbTask.ClientID %>").set_emptyMessage("All Task");
                document.getElementById("cbOverrideRuleProc").checked = false;
                document.getElementById("cbOverrideRuleTsk").checked = false;
                document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = true;
                document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = true;
            }

            function rbClearAll_OnClientClicked(sender, args) {
                $find("<%= rcbGroup.ClientID %>").set_text("");
                $find("<%= rcbGroup.ClientID %>").set_value("");
                $find("<%= rcbGroup.ClientID %>").get_items().clear();
                $find("<%= rcbGroup.ClientID %>").clearSelection;
                $find("<%= rtbGrpName.ClientID %>").set_value("");
                $find("<%= rcbEntity.ClientID%>").set_text("");
                $find("<%= rcbEntity.ClientID%>").set_value("");
                $find("<%= rcbEntity.ClientID %>").get_items().clear();
                $find("<%= rcbEntity.ClientID %>").clearSelection;
                $find("<%= rcbProcess.ClientID %>").set_text("");
                $find("<%= rcbProcess.ClientID %>").set_value("");
                $find("<%= rcbProcess.ClientID %>").get_items().clear;
                $find("<%= rcbProcess.ClientID %>").clearSelection;
                $find("<%= rcbTask.ClientID %>").set_text("");
                $find("<%= rcbTask.ClientID %>").set_value("");
                $find("<%= rcbTask.ClientID %>").get_items().clear;
                $find("<%= rcbTask.ClientID %>").clearSelection;
                $find("<%= rtbCarrierDesc.ClientID %>").set_value("");
                startTime = "";
                selectedProviderIDs = "";
                selectedTrainerIDs = "";
                clearRecords();
                document.getElementById("<%= tblList.ClientID %>").style.display = "none";
                document.getElementById("<%= lblProviderName.ClientID %>").innerHTML = "";
                document.getElementById("<%= lblTrainerName.ClientID %>").innerHTML = "";
                document.getElementById("<%= cbOverrideRuleProc.ClientID %>").checked = false;
                document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").checked = false;
                document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = true;
                document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = true;
            }

            function rgOnboardProcess_OnGridCreated(sender, args) {
                var browserWinHeight, decidedHt;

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

                decidedHt = browserWinHeight - 36;
                decidedHt = decidedHt * 0.15;

                if (decidedHt < 50)
                    decidedHt = 50;

                var rgOnboardProcess = $find("<%= rgOnboardProcess.ClientID %>");
                var scrollArea = sender.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.25;
                if (provdecidedHt < 50)
                    provdecidedHt = 50;

                if (scrollArea != null) {
                    var dataHeight = rgOnboardProcess.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        rgOnboardProcess.GridHeaderDiv.style.marginRight = "0px";
                        rgOnboardProcess.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        rgOnboardProcess.GridHeaderDiv.style.marginRight = "17px";
                        rgOnboardProcess.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rgOnboardProcess_OnCommand(sender, args) {
                args.set_cancel(true);
                if (args.get_commandName() == "Expand") {
                    var rgOnboardProcess = $find("<%= rgOnboardProcess.ClientID %>").get_masterTableView();
                    var rgOnboardTask = $find("<%= rgOnboardTask.ClientID %>").get_masterTableView();
                    var ExpandColumn = sender.get_masterTableView().getColumnByUniqueName("Expand");
                    var CollapseColumn = sender.get_masterTableView().getColumnByUniqueName("Collapse");
                    sender.get_masterTableView().hideColumn(ExpandColumn.get_element().cellIndex);
                    sender.get_masterTableView().showColumn(CollapseColumn.get_element().cellIndex);
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());

                    var currItem = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()];
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("highlightProcess") != "Y") {
                        $(currItem.get_cell("Expand")).addClass("rowselectClm");
                        $(currItem.get_cell("Collapse")).addClass("rowselectClm");
                        $(currItem.get_cell("Process_Dependency")).addClass("rowselectClm");
                        $(currItem.get_cell("entity_type")).addClass("rowselectClm");
                        $(currItem.get_cell("process_code")).addClass("rowselectClm");
                        $(currItem.get_cell("process_desc")).addClass("rowselectClm");
                        $(currItem.get_cell("start_date")).addClass("rowselectClm");
                        $(currItem.get_cell("status")).addClass("rowselectClm");
                        $(currItem.get_cell("completion_date")).addClass("rowselectClm");
                        $(currItem.get_cell("dep_cond")).addClass("rowselectClm");
                        $(currItem.get_cell("provider_trainer_name")).addClass("rowselectClm");
                        $(currItem.get_cell("manually_created_flag")).addClass("rowselectClm");
                    }

                    for (var i = 0; i < sender.get_masterTableView().get_dataItems().length; i++) {
                        if (i != args.get_commandArgument())
                            sender.get_masterTableView().get_dataItems()[i].get_element().childNodes[2].children[0].style.display = "none";
                        else
                            sender.get_masterTableView().get_dataItems()[i].get_element().childNodes[2].children[0].style.display = "";
                    }

                    var wf_proc_txn_id = ""

                    if ($find("<%= rgOnboardProcess.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_proc_txn_id") != null)
                        wf_proc_txn_id = $find("<%= rgOnboardProcess.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_proc_txn_id");

                    $find("<%= rgOnboardTask.ClientID %>").get_element().style.display = "";
                    document.getElementById("<%= lblTask.ClientID %>").style.display = "";
                    $find("<%= ralpMngOnbQueue.ClientID  %>").show("<%= tblMainMngOnbQueue.ClientID %>");
                    $find("<%= rgOnboardProcess.ClientID %>").get_masterTableView().set_dataSource(new Array());
                    PageMethods.GetOnboardTask($find("<%= rgOnboardProcess.ClientID %>").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("wf_process_id")
                                                , wf_proc_txn_id, startTime, GetOnboardTaskSuccess, GetOnboardTaskFailure);
                }
                else if (args.get_commandName() == "Collapse") {
                    var ExpandColumn = sender.get_masterTableView().getColumnByUniqueName("Expand");
                    var CollapseColumn = sender.get_masterTableView().getColumnByUniqueName("Collapse");
                    sender.get_masterTableView().hideColumn(CollapseColumn.get_element().cellIndex);
                    sender.get_masterTableView().showColumn(ExpandColumn.get_element().cellIndex);

                    var currItem = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()];
                    if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("highlightProcess") != "Y") {
                        $(currItem.get_cell("Expand")).removeClass("rowselectClm");
                        $(currItem.get_cell("Collapse")).removeClass("rowselectClm");
                        $(currItem.get_cell("Process_Dependency")).removeClass("rowselectClm");
                        $(currItem.get_cell("entity_type")).removeClass("rowselectClm");
                        $(currItem.get_cell("process_code")).removeClass("rowselectClm");
                        $(currItem.get_cell("process_desc")).removeClass("rowselectClm");
                        $(currItem.get_cell("start_date")).removeClass("rowselectClm");
                        $(currItem.get_cell("status")).removeClass("rowselectClm");
                        $(currItem.get_cell("completion_date")).removeClass("rowselectClm");
                        $(currItem.get_cell("dep_cond")).removeClass("rowselectClm");
                        $(currItem.get_cell("provider_trainer_name")).removeClass("rowselectClm");
                        $(currItem.get_cell("manually_created_flag")).removeClass("rowselectClm");
                    }

                    $find("<%= rgOnboardTask.ClientID %>").get_element().style.display = "none";
                    document.getElementById("<%= lblTask.ClientID %>").style.display = "none";
                }
            }

            function GetOnboardTaskSuccess(result) {
                var rgOnboardTask = $find("<%= rgOnboardTask.ClientID%>").get_masterTableView();
                if (result.length > 0) {
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgOnboardTask.set_virtualItemCount(result[0].RowCount);
                        rgOnboardTask.set_dataSource(result);
                        rgOnboardTask.dataBind();
                        rgOnboardTask.clearSelectedItems();
                        if (rgOnboardTask.get_selectedItems().length == 0)
                            rgOnboardTask.selectItem(rgOnboardTask.get_dataItems()[0].get_element());
                        $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                    }
                    else {
                        $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                        alert(result[0].ErrMsg);
                        return false;
                    }
                }
                else {
                    $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                    rgOnboardTask.set_dataSource(new Array());
                    rgOnboardTask.dataBind();
                }
                rgOnboardTask_OnGridCreated($find("<%= rgOnboardTask.ClientID%>"), '');
            }

            function GetOnboardTaskFailure(result) {
                $find("<%= ralpMngOnbQueue.ClientID  %>").hide("<%= tblMainMngOnbQueue.ClientID %>");
                alert(result.get_message());
            }

            function rgOnboardProcess_OnRowDataBound(sender, args) {
                args.get_item().get_cell("Expand").getElementsByTagName('input')[0].title = "Expand";
                args.get_item().get_cell("Collapse").getElementsByTagName('input')[0].title = "Collapse";

                $(args.get_item().get_cell("Expand")).removeClass("expandedClm");
                $(args.get_item().get_cell("Collapse")).removeClass("expandedClm");
                $(args.get_item().get_cell("Process_Dependency")).removeClass("expandedClm");
                $(args.get_item().get_cell("entity_type")).removeClass("expandedClm");
                $(args.get_item().get_cell("process_code")).removeClass("expandedClm");
                $(args.get_item().get_cell("process_desc")).removeClass("expandedClm");
                $(args.get_item().get_cell("start_date")).removeClass("expandedClm");
                $(args.get_item().get_cell("status")).removeClass("expandedClm");
                $(args.get_item().get_cell("completion_date")).removeClass("expandedClm");
                $(args.get_item().get_cell("dep_cond")).removeClass("expandedClm");
                $(args.get_item().get_cell("provider_trainer_name")).removeClass("expandedClm");
                $(args.get_item().get_cell("manually_created_flag")).removeClass("expandedClm");

                $(args.get_item().get_cell("Expand")).removeClass("rowselectClm");
                $(args.get_item().get_cell("Collapse")).removeClass("rowselectClm");
                $(args.get_item().get_cell("Process_Dependency")).removeClass("rowselectClm");
                $(args.get_item().get_cell("entity_type")).removeClass("rowselectClm");
                $(args.get_item().get_cell("process_code")).removeClass("rowselectClm");
                $(args.get_item().get_cell("process_desc")).removeClass("rowselectClm");
                $(args.get_item().get_cell("start_date")).removeClass("rowselectClm");
                $(args.get_item().get_cell("status")).removeClass("rowselectClm");
                $(args.get_item().get_cell("completion_date")).removeClass("rowselectClm");
                $(args.get_item().get_cell("dep_cond")).removeClass("rowselectClm");
                $(args.get_item().get_cell("provider_trainer_name")).removeClass("rowselectClm");
                $(args.get_item().get_cell("manually_created_flag")).removeClass("rowselectClm");

                if (args.get_dataItem()['highlightProcess'] == "Y") {
                    $(args.get_item().get_cell("Expand")).addClass("expandedClm");
                    $(args.get_item().get_cell("Collapse")).addClass("expandedClm");
                    $(args.get_item().get_cell("Process_Dependency")).addClass("expandedClm");
                    $(args.get_item().get_cell("entity_type")).addClass("expandedClm");
                    $(args.get_item().get_cell("process_code")).addClass("expandedClm");
                    $(args.get_item().get_cell("process_desc")).addClass("expandedClm");
                    $(args.get_item().get_cell("start_date")).addClass("expandedClm");
                    $(args.get_item().get_cell("status")).addClass("expandedClm");
                    $(args.get_item().get_cell("completion_date")).addClass("expandedClm");
                    $(args.get_item().get_cell("dep_cond")).addClass("expandedClm");
                    $(args.get_item().get_cell("provider_trainer_name")).addClass("expandedClm");
                    $(args.get_item().get_cell("manually_created_flag")).addClass("expandedClm");
                }
                var cbmnlCreFlagProc = args.get_item().findElement("cbmnlCreFlagProc");
                if (args.get_item().get_dataItem().manually_created_flag == "Y")
                    cbmnlCreFlagProc.checked = true;
                else
                    cbmnlCreFlagProc.checked = false;
            }

            function BindEmptyOnboardProcess() {
                var rgOnboardProcess = $find("<%= rgOnboardProcess.ClientID%>").get_masterTableView();
                rgOnboardProcess.clearSelectedItems();
                rgOnboardProcess.set_dataSource(new Array());
                rgOnboardProcess.dataBind();
                rgOnboardProcess_OnGridCreated($find("<%= rgOnboardProcess.ClientID%>"), '');
            }

            function rgOnboardTask_OnCommand(sender, args) {
                args.set_cancel(true);
            }

            function rgOnboardTask_OnRowDataBound(sender, args) {
                $(args.get_item().get_cell("task_code")).removeClass("expandedClm");
                $(args.get_item().get_cell("task_desc")).removeClass("expandedClm");
                $(args.get_item().get_cell("task_start_date")).removeClass("expandedClm");
                $(args.get_item().get_cell("task_status")).removeClass("expandedClm");
                $(args.get_item().get_cell("completion_date")).removeClass("expandedClm");
                $(args.get_item().get_cell("dep_cond")).removeClass("expandedClm");
                $(args.get_item().get_cell("ResolvedOwner")).removeClass("expandedClm");
                $(args.get_item().get_cell("username")).removeClass("expandedClm");
                $(args.get_item().get_cell("manually_created_flag")).removeClass("expandedClm");

                if (args.get_dataItem()['highlightTask'] == "Y") {
                    $(args.get_item().get_cell("task_code")).addClass("expandedClm");
                    $(args.get_item().get_cell("task_desc")).addClass("expandedClm");
                    $(args.get_item().get_cell("task_start_date")).addClass("expandedClm");
                    $(args.get_item().get_cell("task_status")).addClass("expandedClm");
                    $(args.get_item().get_cell("completion_date")).addClass("expandedClm");
                    $(args.get_item().get_cell("dep_cond")).addClass("expandedClm");
                    $(args.get_item().get_cell("ResolvedOwner")).addClass("expandedClm");
                    $(args.get_item().get_cell("username")).addClass("expandedClm");
                    $(args.get_item().get_cell("manually_created_flag")).addClass("expandedClm");
                }
                var cbmnlCreFlagTask = args.get_item().findElement("cbmnlCreFlagTask");
                if (args.get_item().get_dataItem().manually_created_flag == "Y")
                    cbmnlCreFlagTask.checked = true;
                else
                    cbmnlCreFlagTask.checked = false;
            }

            function rgOnboardTask_OnGridCreated(sender, args) {
                var browserWinHeight, decidedHt;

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
                var rgOnboardTask = $find("<%= rgOnboardTask.ClientID %>");
                var scrollArea = rgOnboardTask.GridDataDiv;
                var provdecidedHt = browserWinHeight * 0.35;
                if (provdecidedHt < 50)
                    provdecidedHt = 50;
                if (scrollArea != null) {
                    var dataHeight = rgOnboardTask.get_masterTableView().get_element().clientHeight;
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        rgOnboardTask.GridHeaderDiv.style.marginRight = "0px";
                        rgOnboardTask.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        rgOnboardTask.GridHeaderDiv.style.marginRight = "17px";
                        rgOnboardTask.GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }

            function rcbProcess_OnClientItemsRequesting(sender, args) {
                args.get_context()["entity_type"] = $find("<%= rcbEntity.ClientID %>").get_value();
            }

            function rcbProcess_OnClientDropDownOpening(sender, args) {                
                if ($find("<%= rcbEntity.ClientID %>").get_value() == "") {
                    alert("Please select Entity");
                    args.set_cancel(true);
                    return false;
                }
                else
                    sender.requestItems();
            }

            function rcbTask_OnClientItemsRequesting(sender, args) {
                if ($find("<%= rcbProcess.ClientID %>").get_value() != "")
                    args.get_context()["wf_process_id"] = $find("<%= rcbProcess.ClientID %>").get_value();
                else
                    args.get_context()["wf_process_id"] = "";
                    args.get_context()["entity_type"] = $find("<%= rcbEntity.ClientID %>").get_value();
            }

            function rcbTask_OnClientDropDownOpening(sender, args) {
                 if ($find("<%= rcbEntity.ClientID %>").get_value() == "") {
                    alert("Please select Entity");
                    args.set_cancel(true);
                    return false;
                }
                else
                    sender.requestItems();
            }

            function imgMngRefresh_OnClientClick(sender, args) {
                $find("<%= ralpMngOnbQueue.ClientID  %>").show("<%= tblMainMngOnbQueue.ClientID %>");
                PageMethods.GetOnboardProcess($find("<%= rcbEntity.ClientID %>").get_value(), $find("<%= rcbGroup.ClientID %>").get_value()
                    , $find("<%= rcbHealthCenter.ClientID %>").get_value(), selectedProviderIDs
                    , selectedTrainerIDs, $find("<%= rcbCarrier.ClientID %>").get_value()
                    , startTime, GetOnboardProcessSuccess, GetOnboardProcessFailure);

                $find("<%= rgOnboardTask.ClientID %>").get_element().style.display = "none";
                document.getElementById("<%= lblTask.ClientID %>").style.display = "none";
                return false;
            }

            function rcbProcess_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = false;
                }
                else {
                    document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = true;
                    document.getElementById("cbOverrideRuleProc").checked = false;
                }
            }

            function rcbProcess_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = false;
                }
                else {
                    document.getElementById("<%= cbOverrideRuleProc.ClientID %>").disabled = true;
                    document.getElementById("cbOverrideRuleProc").checked = false;
                }
            }

            function rcbTask_OnClientSelectedIndexChanged(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = false;
                }
                else {
                    document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = true;
                    document.getElementById("cbOverrideRuleTsk").checked = false;
                }
            }

            function rcbTask_OnClientDropDownClosed(sender, args) {
                if (sender.get_value() != "") {
                    document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = false;
                }
                else {
                    document.getElementById("<%= cbOverrideRuleTsk.ClientID %>").disabled = true;
                    document.getElementById("cbOverrideRuleTsk").checked = false;
                }
            }
            
        </script>
    </telerik:RadScriptBlock>
    <div>
        <table id="tblMainMngOnbQueue" runat="server" width="100%" style="table-layout: fixed;
            border: 1px">
            <tr>
                <td valign="top" style="width: 600px">
                    <table>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblGroup" runat="server" Text="Group" Width="50px"></asp:Label>
                            </td>
                            <td valign="top" style="width:180px">
                                <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                    Width="170px" DropDownWidth="400px" EnableLoadOnDemand="true" MarkFirstMatch ="true"
                                    TabIndex="1" DataTextField="grp_num" OnClientItemsRequesting="rcbGroup_OnClientItemsRequesting"
                                    OnClientDropDownClosed="rcbGroup_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbGroup_SelectedIndexChanged"
                                    OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                    ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 80px;">
                                                    <asp:Label ID="lblGrpNum" runat="server" Text="Group Num">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                            <table>
                                                    <tr>
                                                        <td align="left" style="width: 80px;">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" >
                                                            #= Attributes.name #     
                                                        </td>
                                                    </tr>
                                                </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetGroups">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblGrpMand" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvGroup" runat="server" Display="Dynamic" ValidationGroup="vgMngOnbordQueue"
                                    ControlToValidate="rtbGrpName" ErrorMessage="Please select Group" ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top">
                                <telerik:RadTextBox ID="rtbGrpName" runat="server" ReadOnly="true" Width="300px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event);">
                                </telerik:RadTextBox>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbCreateQueue" runat="server" Text="Create Queue" AutoPostBack="false"
                                        TabIndex="11" OnClientClicking="rbCreateQueue_OnClientClicking" OnClientClicked="rbCreateQueue_OnClientClicked"
                                        ValidationGroup="vgMngOnbordQueue" Width="100px" CausesValidation="false">
                                </telerik:RadButton>
                            </td>
                            <td valign="top">
                                <telerik:RadButton ID="rbClearAll" runat="server" Text="Clear All" AutoPostBack="false"
                                        TabIndex="12" OnClientClicked="rbClearAll_OnClientClicked" Width="100px">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td valign="top">
                                <asp:Label ID="lblEntity" runat="server" Text="Entity " Width="70px"></asp:Label>
                            </td>
                            <td valign="top" style="width: 160px" colspan="4">
                                <telerik:RadComboBox ID="rcbEntity" runat="server" EnableLoadOnDemand="True" EmptyMessage="Select"
                                    Width="170px" TabIndex="2" OnClientSelectedIndexChanged="rcbEntity_OnClientSelectedIndexChanged"
                                    OnClientDropDownClosed="rcbEntity_OnClientDropDownClosed">
                                    <Items>
                                        <telerik:RadComboBoxItem Text="SCHOOL" Value="SCHOOL" />
                                        <telerik:RadComboBoxItem Text="FACILITY" Value="FACILITY" />
                                        <telerik:RadComboBoxItem Text="PROVIDER" Value="PROVIDER" />
                                        <telerik:RadComboBoxItem Text="TRAINER" Value="TRAINER" />
                                        <telerik:RadComboBoxItem Text="PROV_FACILITY" Value="PROV_FACILITY" />
                                        <telerik:RadComboBoxItem Text="CARRIER_SCHOOL" Value="CARRIER_SCHOOL" />
                                        <telerik:RadComboBoxItem Text="TRAINER_FACILITY" Value="TRAINER_FACILITY" />
                                    </Items>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblMandEntity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvEntity" runat="server" Display="Dynamic" ValidationGroup="vgMngOnbordQueue"
                                    ControlToValidate="rcbEntity" ErrorMessage="Please select Entity" ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>                            
                        </tr>                                                 
                        <tr id="trHCInfo" runat="server" style="display: none;">
                            <td valign="top">
                                <asp:Label ID="lblHCName" runat="server" Text="Facility" Width="70px"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbHealthCenter" runat="server" DataTextField="amd_facility_code"
                                    EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true"
                                    DataValueField="hc_id" AppendDataBoundItems="true" Width="170px" DropDownWidth="310px"
                                    EmptyMessage="Select" OnClientDropDownOpening="rcbHealthCenter_OnClientDropDownOpening"
                                    TabIndex="3" OnClientSelectedIndexChanged="rcbHealthCenter_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequesting="rcbHealthCenter_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientDropDownClosed="rcbHealthCenter_OnClientDropDownClosed"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 70px;">
                                                    <asp:Label ID="lblHCCode" runat="server" Text="Code">
                                                    </asp:Label>
                                                </td>
                                                <td align="left">
                                                    <asp:Label ID="lblEHCName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                            <table>
                                                    <tr>
                                                        <td align="left" style="width: 70px;">
                                                            #= Text #  
                                                        </td>
                                                        <td align="left" >
                                                                #= Attributes.hc_name #      
                                                        </td>
                                                    </tr>
                                                </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ManageOnboardQueue.aspx" Method="GetHeathCenter">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblMandHCName" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvHCName" runat="server" Display="Dynamic" ValidationGroup="vgMngOnbordQueue"
                                    ControlToValidate="rcbHealthCenter" ErrorMessage="Please select Facility" ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" colspan="3">
                                <telerik:RadTextBox ID="rtbHealthCenter" runat="server" ReadOnly="true" Width="300px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr id="trProv" runat="server" style="display: none;">
                            <td valign="top">
                                <asp:Label ID="lblProv" runat="server" Text="Provider" Width="70px"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbProvider" runat="server" DataTextField="full_name" EnableLoadOnDemand="true"
                                    AutoPostBack="false" HighlightTemplatedItems="true" DataValueField="pm_res_id"
                                    AppendDataBoundItems="true" Width="170px" EmptyMessage="Select" DropDownWidth="250px"
                                    TabIndex="4" OnClientDropDownOpening="rcbProvider_OnClientDropDownOpening" OnClientSelectedIndexChanged="rcbProvider_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequesting="rcbProvider_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbProvider_OnClientItemsRequested" OnClientDropDownClosed="rcbProvider_OnClientDropDownClosed"
                                    MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" CheckBoxes="true" Localization-ItemsCheckedString="Providers Selected"
                                    Localization-AllItemsCheckedString="All Providers Selected" EnableCheckAllItemsCheckBox="true" Localization-CheckAllString="Select All Provider"
                                    OnClientCheckAllChecked="rcbProvider_OnClientCheckAllChecked" OnClientItemChecked ="rcbProvider_OnClientItemChecked">                                    
                                    <WebServiceSettings Path="ManageOnboardQueue.aspx" Method="GetProvider">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblMandProv" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvProv" runat="server" Display="Dynamic" ValidationGroup="vgMngOnbordQueue"
                                    ControlToValidate="rcbProvider" ErrorMessage="Please select Provider" ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" colspan="3">
                                <asp:Label ID="lblProviderName" runat ="server" Width="500px" ></asp:Label>
                            </td>
                        </tr>
                        <tr id="trTrainer" runat="server" style="display: none;">
                            <td valign="top">
                                <asp:Label ID="lblTrainer" runat="server" Text="Trainer" Width="70px"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbTrainer" runat="server" DataTextField="trainer_name"
                                    EnableLoadOnDemand="true" AutoPostBack="false" HighlightTemplatedItems="true"
                                    DataValueField="ath_trainer_id" AppendDataBoundItems="true" Width="170px" DropDownWidth="200px"
                                    EmptyMessage="Select" OnClientDropDownOpening="rcbTrainer_OnClientDropDownOpening"
                                    TabIndex="5" OnClientSelectedIndexChanged="rcbTrainer_OnClientSelectedIndexChanged"
                                    OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequesting="rcbTrainer_OnClientItemsRequesting"
                                    OnClientItemsRequested="rcbTrainer_OnClientItemsRequested" MarkFirstMatch="true"
                                    ChangeTextOnKeyBoardNavigation="true" CheckBoxes="true" Localization-ItemsCheckedString="Trainers Selected"
                                    Localization-AllItemsCheckedString="All Trainers Selected" EnableCheckAllItemsCheckBox="true" Localization-CheckAllString="Select All Trainer"
                                    OnClientCheckAllChecked="rcbTrainer_OnClientCheckAllChecked" OnClientItemChecked ="rcbTrainer_OnClientItemChecked">                                    
                                    <WebServiceSettings Path="ManageOnboardQueue.aspx" Method="GetTrainer">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblMandTrainer" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvTrainer" runat="server" Display="Dynamic" ValidationGroup="vgMngOnbordQueue"
                                    ControlToValidate="rcbTrainer" ErrorMessage="Please select Trainer" ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" colspan="3">
                                <asp:Label ID="lblTrainerName" runat ="server" Width="500px" ></asp:Label>
                            </td>
                        </tr>
                        <tr id="trCarrier" runat="server" style="display: none;">
                            <td valign="top">
                                <asp:Label ID="lblCarrName" runat="server" Text="Carrier" Width="70px"></asp:Label>
                            </td>
                            <td valign="top">
                                <telerik:RadComboBox ID="rcbCarrier" runat="server" AppendDataBoundItems="true" EmptyMessage="Select"
                                    Width="170px" DropDownWidth="400px" AutoPostBack="false" EnableLoadOnDemand="true"
                                    DataValueField="wf_carr_id" DataTextField="wf_carr_code" EnableTextSelection="true"
                                    TabIndex="6" MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" OnClientDropDownClosed="rcbCarrier_OnClientDropDownClosed"
                                    OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                    HighlightTemplatedItems="true" OnClientSelectedIndexChanged="rcbCarrier_OnClientSelectedIndexChanged">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 150px;">
                                                    <asp:Label ID="lblcarrcode" runat="server" Text="Code">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 200px;">
                                                    <asp:Label ID="lblCarrName" runat="server" Text="Name">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" style="width: 150px;">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" style="width: 200px;">
                                                            #= Attributes.wf_carr_name #
                                                        </td>
                                                    </tr>
                                                    </table>
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="ManageOnboardQueue.aspx" Method="GetCarrier">
                                    </WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblMandCarr" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                </br>
                                <asp:RequiredFieldValidator ID="rfvCarrier" runat="server" Display="Dynamic" ValidationGroup="vgMngOnbordQueue"
                                    ControlToValidate="rcbCarrier" ErrorMessage="Please select Carrier" ForeColor="Red">
                                </asp:RequiredFieldValidator>
                            </td>
                            <td valign="top" colspan="3">
                                <telerik:RadTextBox ID="rtbCarrierDesc" runat="server" ReadOnly="true" Width="300px"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" Onkeydown="PreventBackSpaceTemp(this,event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                        <td valign="top">
                            <asp:Label ID="lblProc" runat="server" Text="Process" Width="70px"></asp:Label>
                        </td>
                        <td valign="top" style="width: 160px">
                        <telerik:RadComboBox ID="rcbProcess" runat="server" EnableLoadOnDemand="True" EmptyMessage="All Process"
                        Width="170px" DropDownWidth="490px" MarkFirstMatch ="true"
                        TabIndex="7" DataTextField="process_code" OnClientItemsRequesting="rcbProcess_OnClientItemsRequesting"                                  
                        OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested"
                        OnClientDropDownOpening ="rcbProcess_OnClientDropDownOpening" OnClientSelectedIndexChanged ="rcbProcess_OnClientSelectedIndexChanged"
                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" OnClientDropDownClosed ="rcbProcess_OnClientDropDownClosed">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                   <td align="left" style="width: 150px;">
                                        <asp:Label ID="lblCode" runat="server" Text="Code">
                                        </asp:Label>
                                   </td>
                                    <td align="left">
                                        <asp:Label ID="lblDesc" runat="server" Text="Description">
                                        </asp:Label>
                                    </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table>
                                <tr>
                                    <td align="left" style="width: 150px;">
                                        #= Text #
                                    </td>
                                    <td align="left" >
                                        #= Attributes.process_desc #     
                                    </td>
                                </tr>
                            </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="ManageOnboardQueue.aspx" Method="GetProcess">
                        </WebServiceSettings>
                        </telerik:RadComboBox>
                        </td>
                        <td valign="top"  colspan="3">
                            <asp:CheckBox ID="cbOverrideRuleProc" runat="server" Text="Override Rule" TabIndex ="8" Enabled ="false" />
                        </td>                           
                        </tr>  
                        <tr>
                        <td valign="Top" >
                            <asp:Label ID="lblTsk" runat="server" Text="Task" Width="70px"></asp:Label>
                        </td>
                        <td valign="top" style="width: 160px" >
                        <telerik:RadComboBox ID="rcbTask" runat="server" EnableLoadOnDemand="True" EmptyMessage="All Task"
                        Width="170px" DropDownWidth="600px" MarkFirstMatch ="true"
                        TabIndex="9" DataTextField="task_code" OnClientItemsRequesting="rcbTask_OnClientItemsRequesting"
                        OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequested="rcb_OnClientItemsRequested" OnClientSelectedIndexChanged ="rcbTask_OnClientSelectedIndexChanged"
                        OnClientDropDownOpening ="rcbTask_OnClientDropDownOpening" OnClientDropDownClosed ="rcbTask_OnClientDropDownClosed"
                        ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false">
                        <HeaderTemplate>
                            <table>
                                <tr>
                                <td align="left" style="width: 150px;">
                                    <asp:Label ID="lblProcCode" runat="server" Text="Process Code">
                                    </asp:Label>
                                </td>
                                <td align="left" style="width: 150px;">
                                    <asp:Label ID="lblProcDesc" runat="server" Text="Process Desc">
                                    </asp:Label>
                                </td>
                                <td align="left" style="width: 150px;">
                                    <asp:Label ID="TskCode" runat="server" Text="Task Code" > </asp:Label>
                                </td>
                                <td align="left" >
                                    <asp:Label ID="TskDesc" runat="server" Text="Task Desc" > </asp:Label>
                                </td>
                                </tr>
                            </table>
                        </HeaderTemplate>
                        <ClientItemTemplate>
                            <table>
                                <tr>
                                <td align="left" style="width: 150px;">
                                    #= Attributes.process_code #
                                </td>
                                <td align="left" style="width: 150px;">
                                    #= Attributes.process_desc #     
                                </td>
                                <td align="left" style="width: 150px;">
                                    #= Text #
                                </td>
                                <td align="left">
                                    #= Attributes.task_desc #
                                </td>
                                </tr>
                          </table>
                        </ClientItemTemplate>
                        <WebServiceSettings Path="ManageOnboardQueue.aspx" Method="GetTask">
                        </WebServiceSettings>
                        </telerik:RadComboBox>
                        </td>
                        <td valign="top" colspan="3">
                            <asp:CheckBox ID="cbOverrideRuleTsk" runat="server" Text="Override Rule" TabIndex ="10" Enabled ="false" />
                        </td>
                        </tr> 
                </table>
               </td>
         </tr>        
            <tr id="tblList" runat="server" valign="top" style="display: none;">
                <td>
                    <table style="table-layout: fixed" width="100%">
                        <tr>
                            <td>
                                <asp:Label ID="lblProcess" runat="server" Text="Process(es)"></asp:Label>
                                <telerik:RadGrid ID="rgOnboardProcess" runat="server" AllowSorting="false" AutoGenerateColumns="false"
                                    Width="100%" PageSize="50">
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <Selecting AllowRowSelect="false" />
                                        <ClientEvents OnCommand="rgOnboardProcess_OnCommand" OnGridCreated="rgOnboardProcess_OnGridCreated"
                                            OnRowDataBound="rgOnboardProcess_OnRowDataBound" />
                                    </ClientSettings>
                                    <MasterTableView HeaderStyle-HorizontalAlign="Center" HierarchyLoadMode="Client" CommandItemDisplay="Top"
                                        ClientDataKeyNames="wf_process_id,wf_proc_txn_id,highlightProcess" ExpandCollapseColumn-Display="false"
                                        AllowMultiColumnSorting="true" ItemStyle-VerticalAlign="Top" PageSize="50">
                                        <CommandItemTemplate>
                                            <table id="tblCmdMngQueue" runat="server" width="100%">
                                                <tr>                                                    
                                                    <td align="right" style=" white-space: nowrap; vertical-align: top;">
                                                            <asp:ImageButton ID="imgMngRefresh" runat="server" ToolTip="Refresh" Width="18px" Height="18px" ImageUrl="~/picture/Refresh.png"
                                                                OnClientClick="return imgMngRefresh_OnClientClick(this);" />
                                                        </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <NoRecordsTemplate>
                                            <div style="text-align: left">
                                                No Records to display
                                            </div>
                                        </NoRecordsTemplate>
                                        <Columns>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" ImageUrl="../Picture/SinglePlus.gif"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="4%" ItemStyle-Width="4%"
                                                ItemStyle-VerticalAlign="Top" CommandName="Expand" UniqueName="Expand">
                                            </telerik:GridButtonColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" ImageUrl="../Picture/SingleMinus.gif"
                                                ItemStyle-HorizontalAlign="Center" HeaderStyle-Width="4%" ItemStyle-Width="4%"
                                                ItemStyle-VerticalAlign="Top" CommandName="Collapse" UniqueName="Collapse">
                                            </telerik:GridButtonColumn>
                                            <telerik:GridBoundColumn HeaderText="Entity" UniqueName="entity_type" DataField="entity_type"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="10%"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="entity_type">
                                                <ItemStyle HorizontalAlign="left" Width="10%" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Provider" UniqueName="provider_trainer_name" DataField="provider_trainer_name"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="10%"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="provider_trainer_name">
                                                <ItemStyle HorizontalAlign="left" Width="10%" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Code" UniqueName="process_code" DataField="process_code"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="17%"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="process_code">
                                                <ItemStyle HorizontalAlign="left" Width="17%" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Description" UniqueName="process_desc" DataField="process_desc"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="25%"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="process_desc">
                                                <ItemStyle HorizontalAlign="left" Width="25%" Wrap="true" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Start Date" UniqueName="start_date" DataField="start_date"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="8%"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="start_date">
                                                <ItemStyle HorizontalAlign="Center" Width="8%" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Status" UniqueName="status" DataField="status"
                                                HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true" HeaderStyle-Width="10%"
                                                HeaderStyle-VerticalAlign="Middle" SortExpression="status">
                                                <ItemStyle HorizontalAlign="left" Width="10%" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Completion Date" UniqueName="completion_date"
                                                DataField="completion_date" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="8%" HeaderStyle-VerticalAlign="Middle" SortExpression="completion_date">
                                                <ItemStyle HorizontalAlign="Center" Width="8%" Wrap="false" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="manually_created_flag" HeaderText="Manually Created?" 
                                                AutoPostBackOnFilter="true" SortExpression="manually_created_flag" FilterControlAltText="Filter manually_created_flag column"
                                                UniqueName="manually_created_flag">
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbmnlCreFlagProc" runat="server" Enabled="false" />                                                
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="7%"
                                                    Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="7%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Dependency" UniqueName="dep_cond" DataField="dep_cond"
                                                Visible="false" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                                HeaderStyle-Width="0px" HeaderStyle-VerticalAlign="Middle" SortExpression="dep_cond">
                                                <ItemStyle HorizontalAlign="left" Width="0px" Wrap="true" VerticalAlign="Top" />
                                            </telerik:GridBoundColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                            </td>
                        </tr>
                    </table>
                    <table id="tblOnboardTask" runat="server">
                        <tr>
                            <td style="padding-left: 15px; padding-top: 0px; padding-bottom: 0px">
                                <asp:Label ID="lblTask" runat="server" Text="Task(s)"></asp:Label>
                                <telerik:RadGrid ID="rgOnboardTask" runat="server" AllowFilteringByColumn="false"
                                    Width="95%" AutoGenerateColumns="false" HeaderStyle-HorizontalAlign="Center"
                                    SkinID="Custom" PageSize="50">
                                    <ItemStyle BackColor="#FFE4E1" />
                                    <AlternatingItemStyle BackColor="#FFE4E1" />
                                    <ClientSettings EnablePostBackOnRowClick="false">
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                        <ClientEvents OnCommand="rgOnboardTask_OnCommand" OnGridCreated="rgOnboardTask_OnGridCreated"
                                            OnRowDataBound="rgOnboardTask_OnRowDataBound" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" ItemStyle-VerticalAlign="Top" PageSize="50">
                                        <CommandItemSettings />
                                        <Columns>
                                            <telerik:GridBoundColumn HeaderText="Code" DataField="task_code" SortExpression="task_code"
                                                UniqueName="task_code" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="true">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Description" DataField="task_desc" SortExpression="task_desc"
                                                UniqueName="task_desc" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="150px" ItemStyle-Width="150px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Owner" DataField="username" SortExpression="username"
                                                UniqueName="username" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Start Date" DataField="task_start_date" SortExpression="task_start_date"
                                                UniqueName="task_start_date" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="70px" ItemStyle-Width="70px" ItemStyle-HorizontalAlign="Center"
                                                HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Status" DataField="task_status" SortExpression="task_status"
                                                UniqueName="task_status" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Completion Date" DataField="completion_date"
                                                SortExpression="completion_date" UniqueName="completion_date" HeaderStyle-Font-Bold="true"
                                                ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false" HeaderStyle-Width="100px"
                                                ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Center" HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridBoundColumn HeaderText="Resolver" DataField="ResolvedOwner" SortExpression="ResolvedOwner"
                                                UniqueName="ResolvedOwner" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="100px" ItemStyle-Width="100px" ItemStyle-HorizontalAlign="Left"
                                                HeaderStyle-Wrap="false">
                                            </telerik:GridBoundColumn>
                                            <telerik:GridTemplateColumn DataField="manually_created_flag" HeaderText="Manually Created?" 
                                                AutoPostBackOnFilter="true" SortExpression="manually_created_flag" FilterControlAltText="Filter manually_created_flag column"
                                                UniqueName="manually_created_flag" >
                                                <ItemTemplate>
                                                    <asp:CheckBox ID="cbmnlCreFlagTask" runat="server" Enabled="false" />                                                
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="true" Width="8%"
                                                    Font-Bold="true" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="8%" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridBoundColumn HeaderText="Dependency" DataField="dep_cond" SortExpression="dep_cond"
                                                Visible="false" UniqueName="dep_cond" HeaderStyle-Font-Bold="true" ItemStyle-VerticalAlign="Top"
                                                ItemStyle-Wrap="false" HeaderStyle-Width="0px" ItemStyle-Width="0px" ItemStyle-HorizontalAlign="left"
                                                HeaderStyle-Wrap="false">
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
    </div>
    </form>
</body>
</html>
