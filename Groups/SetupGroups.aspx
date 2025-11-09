<%@ Page Language="VB" AutoEventWireup="false" CodeFile="SetupGroups.aspx.vb" Inherits="Groups_SetupGroups" %>

<%@ Register Src="~/Tools/ucSearchGroup.ascx" TagName="ucSearchGroup" TagPrefix="uc1" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="UC" %>
<%@ Register Src="~/Tools/ucPartySearch.ascx" TagName="ucPartySearch" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientNotes.ascx" TagName="ucClientNote" TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
    <style type="text/css">
        .rgAdvPart {
            display: none;
        }

        .column1 {
            float: left;
            width: 150px;
            margin: 0;
            padding: 0 5px 0 0;
            list-style-type: none;
        }

        .column2 {
            float: left;
            width: 100px;
            margin: 0;
            padding: 0 5px 0 0;
            list-style-type: none;
        }

        .column3 {
            float: left;
            width: 180px;
            margin: 0;
            padding: 0 5px 0 0;
            list-style-type: none;
            word-wrap: break-word;
        }

        div.RadComboBoxDropDown .rcbCheckBox, div.RadComboBoxDropDown .rcbCheckAllItemsCheckBox {
            vertical-align: middle;
            float: left;
            margin: 0;
            padding: 0 5px 0 0;
            line-height: 14px;
        }
    </style>
</head>
<body>
    <form id="fmSetupGroups" runat="server">
        <telerik:RadScriptManager ID="rsmSetUpGroups" runat="server" EnablePageMethods="true">
            <Scripts>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js"></asp:ScriptReference>
                <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js"></asp:ScriptReference>
            </Scripts>
        </telerik:RadScriptManager>
        <telerik:RadAjaxManager ID="rampGroups" runat="server">
            <AjaxSettings>
                <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                    <UpdatedControls>
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpSetupGroup" />
                        <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                    </UpdatedControls>
                </telerik:AjaxSetting>
            </AjaxSettings>
        </telerik:RadAjaxManager>
        <telerik:RadAjaxLoadingPanel ID="ralpSetupGroup" runat="server">
        </telerik:RadAjaxLoadingPanel>
        <telerik:RadScriptBlock ID="rsbSetUpGroups" runat="server">
            <script type="text/javascript">

                var lnkRepLocFilter = "Y";
                var lnkAddFilter = "Y";
                var lnkConFilter = "Y";
                var lnkAltKeyFilter = "Y";
                var lnkPortFilter = "Y";
                var lnkCustServFilter = "Y";
                var lnkProvServFilter = "Y";
                var currentUpdatedControl = "";
                var IntPtyNumOvrWrt = "N";
                var InterPtyNumChange;
                var conMode = "";
                var selFirstItemRepLoc = "N";
                var lnkDoceboFilter = "Y";
                var rep_loc_id, user_role, port_user_id, docebo_user_id;
                var RepLocList = "";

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

                window.onresize = onresize();

                function onresize() {
                    ResizeWindow();
                }

                var browserWinHeight, browserWinWidth;
                function ResizeWindow() {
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
                    rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                }

                function pageLoad() {
                    $(document).ready(function () { $("input").attr("autocomplete", "off"); });
                    $telerik.findControl(document, "rcbGroups").get_inputDomElement().focus();

                    if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == "") {
                        BindEmptyGroupsGrid();
                        ResizeWindow();
                        BindEmptyRepLocGrid();
                        if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPADDRESS") {
                            BindEmptyAddressGrid()
                            if (lnkAddFilter == "Y") {
                                $telerik.findElement($find("<%= rgAddress.ClientID %>").get_element(), "lnkAddShowFilter").click();
                            }
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCONTACT") {
                            BindEmptyGrpContactGrid();
                            if (lnkConFilter == "Y") {
                                $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                            }
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPALTKEYS") {
                            BindEmptyGrpAltKeyGrid();
                            if (lnkAltKeyFilter == "Y") {
                                $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                            }
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCUSTSERV") {
                            BindEmptyGrpCustServiceGrid();
                            if (lnkCustServFilter == "Y") {
                                $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkGrpCustmFilt").click();
                            }
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                            BindEmptyProvServGrid();
                            if (lnkProvServFilter == "Y") {
                                $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter").click();
                            }
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPORTLINK") {
                            BindEmpGrpPortalLinkGrid();
                            if (lnkPortFilter == "Y") {
                                $telerik.findElement($find("<%= rgGrpPortalLink.ClientID %>").get_element(), "lnkPortLnkFilter").click();
                            }
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPDOCEBO") {
                            BindEmptyDocebousers();
                            if (lnkDoceboFilter == "Y") {
                                $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID %>").get_element(), "lnkDoceboFilter").click();
                            }
                        }

                    }
                    else {
                        if (document.getElementById("<%= hfExecuteCount.ClientID %>").value == "SUCCESS") {
                            // $find("<= rtbWarn.ClientID %>").set_visible(true);
                            document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = '';
                            document.getElementById("<%=imgNotes.ClientID %>").style.display = 'none';
                        }
                        else {
                            // $find("<= rtbWarn.ClientID %>").set_visible(false);
                            document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = 'none';
                            document.getElementById("<%=imgNotes.ClientID %>").style.display = '';
                        }
                        lnkAddFilter = "Y";
                        lnkConFilter = "Y";
                        lnkAltKeyFilter = "Y";
                        lnkPortFilter = "Y";
                        lnkCustServFilter = "Y";
                        lnkProvServFilter = "Y";
                        lnkDoceboFilter = "Y";
                        BindSetupGroupsGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                    }
                    if ($telerik.findElement($find("<%= rgRepLocation.ClientID%>").get_element(), "lnkRptShowFilter").innerHTML = "Hide Filter")
                        $telerik.findElement($find("<%= rgRepLocation.ClientID%>").get_element(), "lnkRptShowFilter").click();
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

                function CheckBox_OnKeyDown(sender, args) {
                    return !((args.keyCode == 10) || (args.keyCode == 13) || (args.keyCode == 8));
                }

                function onkeypress() {
                    var charInp = window.event.keyCode;
                    if (charInp == 13) {
                        return false;
                    }
                }


                function imgbtnFind_OnClientClick(sender) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }

                    ucSearchGroup("", "Y");
                    return false;
                }

                function imgbtnSetAdd_OnClientClick(sender) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                    var rcbGroup = $telerik.findControl(rgGroups.get_element(), "rcbGroup");
                    rcbGroup.trackChanges();
                    rcbGroup.clearSelection();
                    rcbGroup.get_items().clear();
                    rcbGroup.set_text("");
                    rcbGroup.set_value("");
                    rcbGroup.commitChanges();
                    // $find("<= rtbWarn.ClientID %>").set_visible(false);
                    document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = 'none';
                    document.getElementById("<%=imgNotes.ClientID %>").style.display = '';
                    document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = "";
                    BindEmptyGroupsGrid();
                    BindEmptyRepLocGrid();
                    $find("<%= rtbGroupNum.ClientID %>").set_value("");
                    $find("<%= rtbGroupName.ClientID %>").set_value("");
                    $find("<%= rcbCobraAdmin.ClientID %>").set_text("No COBRA election");
                    $find("<%= rcbCobraAdmin.ClientID %>").set_value("N");
                    $find("<%= rtbGroupTaxId.ClientID %>").set_value("");
                    $find("<%= rtbMPICCode.ClientID %>").set_value("");
                    $find("<%= rtbMBIGrpnum.ClientID %>").set_value("");
                    document.getElementById("<%= chInsSchoolFlag.ClientID %>").checked = false;
                    document.getElementById("<%= chInsK12Flag.ClientID %>").checked = false;
                    document.getElementById("<%= chInsCorpFlag.ClientID %>").checked = false;
                    document.getElementById("<%= hfGrpMode.ClientID %>").value = "INSERT";

                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPADDRESS") {
                        BindEmptyAddressGrid();
                        if (lnkAddFilter == "Y") {
                            $telerik.findElement($find("<%= rgAddress.ClientID %>").get_element(), "lnkAddShowFilter").click();
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCONTACT") {
                        BindEmptyGrpContactGrid();
                        BindEmptyGrpContactInfoGrid();
                        if (lnkConFilter == "Y") {
                            $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPALTKEYS") {
                        BindEmptyGrpAltKeyGrid();
                        if (lnkAltKeyFilter == "Y") {
                            $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCUSTSERV") {
                        BindEmptyGrpCustServiceGrid();
                        if (lnkCustServFilter == "Y") {
                            $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkGrpCustmFilt").click();
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        BindEmptyProvServGrid();
                        if (lnkProvServFilter == "Y") {
                            $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter").click();
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPORTLINK") {
                        BindEmpGrpPortalLinkGrid();
                        if (lnkPortFilter == "Y") {
                            $telerik.findElement($find("<%= rgGrpPortalLink.ClientID %>").get_element(), "lnkPortLnkFilter").click();
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPDOCEBO") {
                        BindEmptyDocebousers();
                        if (lnkDoceboFilter == "Y") {
                            $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID %>").get_element(), "lnkDoceboFilter").click();
                        }
                    }

                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    var rcbGroups = $telerik.findControl(rgGroups.get_element(), "rcbGroups");
                    rcbGroups.set_text("");
                    rcbGroups.get_items().clear();
                    $find("<%= rwGroups.ClientID %>").set_title("Add Group: ");
                    $find("<%= rwGroups.ClientID %>").show();
                    $find("<%= rtbGroupNum.ClientID %>").focus();
                    return false;
                }

                function ucSearchGroupResult(grpNum, grpID, ACAReport, GroupName, context) {
                    var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                    var rcbGroup = $telerik.findControl(rgGroups.get_element(), "rcbGroups");
                    if (rcbGroup == null) {
                        rcbGroup = rgGroups.get_dataItems(0)[0].findControl("rcbGroup");
                    }
                    rcbGroup.clearSelection();
                    rcbGroup.get_items().clear();
                    rcbGroup.set_value(grpID);
                    document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = grpID;
                    ucExecuteNote();
                }

                function ucExecuteNoteReturn() {
                    // var rtbWarn = $find("<= rtbWarn.ClientID %>");
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    if (document.getElementById("<%= hfExecuteCount.ClientID %>").value == "SUCCESS") {
                        //  $find("<= rtbWarn.ClientID %>").set_visible(true);
                        document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = '';
                        document.getElementById("<%=imgNotes.ClientID %>").style.display = 'none';
                    }
                    else {
                        //  $find("<= rtbWarn.ClientID %>").set_visible(false);
                        document.getElementById("<%=imgWarnNotes.ClientID %>").style.display = 'none';
                        document.getElementById("<%=imgNotes.ClientID %>").style.display = '';
                    }
                    BindSetupGroupsGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value)
                }

                function rcb_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_value(sender.get_highlightedItem().get_value());
                        }
                    }
                }

                function rtsGroupModule_OnClientTabSelecting(sender, args) {
                    if (sender.get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rtsGroupModule_OnClientTabSelected(sender, args) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPADDRESS") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpAddress.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyAddressGrid();
                            if (lnkAddFilter == "Y") {
                                $telerik.findElement($find("<%= rgAddress.ClientID %>").get_element(), "lnkAddShowFilter").click();
                            }
                        }
                        else {
                            BindAddressGrid();
                            if (lnkAddFilter == "Y") {
                                $telerik.findElement($find("<%= rgAddress.ClientID %>").get_element(), "lnkAddShowFilter").click();
                            }
                        }
                        rgAddress_GridCreated($find("<%= rgAddress.ClientID %>"), '');
                        rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCONTACT") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }

                        if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyGrpContactGrid();
                            if (lnkConFilter == "Y") {
                                $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                            }
                        }
                        else {
                            BindGrpContactGrid();
                            if (lnkConFilter == "Y") {
                                $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                            }
                        }
                        rgContacts_GridCreated($find("<%= rgContacts.ClientID %>"), '');
                        rgContactsInfo_GridCreated($find("<%= rgContactsInfo.ClientID %>"), '');

                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCUSTSERV") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpCustomerService.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyGrpCustServiceGrid();
                            if (lnkCustServFilter == "Y") {
                                $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkGrpCustmFilt").click();
                            }
                        }
                        else {
                            BindGrpCustServiceGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);

                            if (lnkCustServFilter == "Y") {
                                $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkGrpCustmFilt").click();
                            }
                            rgCustomerService_OnGridCreated($find("<%= rgCustomerService.ClientID %>"), '');
                            rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                        }

                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblProvidedServices.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyProvServGrid();
                            if (lnkProvServFilter == "Y") {
                                $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter").click();
                            }
                        }
                        else {
                            BindProvServGrid();

                            if (lnkProvServFilter == "Y") {
                                $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter").click();
                            }
                            rgGrpProvService_OnGridCreated($find("<%= rgGrpProvService.ClientID %>"), '');
                            rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPORTLINK") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpPortalLinks.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }

                        if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmpGrpPortalLinkGrid();
                            if (lnkPortFilter == "Y") {
                                $telerik.findElement($find("<%= rgGrpPortalLink.ClientID %>").get_element(), "lnkPortLnkFilter").click();
                            }
                        }
                        else {
                            BindGrpPortalLinkGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                            if (lnkPortFilter == "Y") {
                                $telerik.findElement($find("<%= rgGrpPortalLink.ClientID %>").get_element(), "lnkPortLnkFilter").click();
                            }
                            rgGrpPortalLink_GridCreated($find("<%= rgGrpPortalLink.ClientID %>"), '');
                            rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPALTKEYS") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpAltKeys.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }

                        if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyGrpAltKeyGrid();
                            if (lnkAltKeyFilter == "Y") {
                                $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                            }
                        }
                        else {
                            BindGrpAltKeyGrid();
                            if (lnkAltKeyFilter == "Y") {
                                $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                            }
                            rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                            rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                        }
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPDOCEBO") {
                        if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyDocebousers();
                            if (lnkDoceboFilter == "Y") {
                                $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID %>").get_element(), "lnkDoceboFilter").click();
                           }
                       }
                       else {
                           BindDoceboBranchcode();
                           if (lnkDoceboFilter == "Y") {
                               $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID %>").get_element(), "lnkDoceboFilter").click();
                           }
                           rgSetupDoceboUser_OnGridCreated($find("<%= rgSetupDoceboUser.ClientID %>"), '');
                        }
                    }

                }

                function imgNotes_OnClientClick(sender) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    if ($find("<%=rgGroups.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindEmptyNotesGrid();
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfExecFlag").value = "N";
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfContextId").value = "GRP_ID";
                        document.getElementById("<%= ucClientNotes.ClientID %>" + "_hfGrpID").value = $find("<%=rgGroups.ClientID %>").get_masterTableView().get_dataItems()[0].getDataKeyValue("grp_id");
                        $find("<%= ucClientNotes.ClientID %>" + "_rwNotes").show();
                        GetBindNotes();
                    } else {
                        alert("Please select a group or save if this is a new group");
                    }
                    return false;
                }

                //-----------------------------Groups Grid Starts---------------------------------------------------------------------------------------------------------------//
                function GetgrpSuccess(result) {
                    if ($find("<%= rgGroups.ClientID %>") != null) {
                        var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgGroups.set_dataSource(result);
                            rgGroups.dataBind();
                            if (currentUpdatedControl == "") {
                                currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                                $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            }
                            BindRepLocGrid();

                            if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCUSTSERV") {
                                if (currentUpdatedControl == "") {
                                    currentUpdatedControl = "<%= tblGrpCustomerService.ClientID %>";
                                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                                }
                                if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                                    BindEmptyGrpCustServiceGrid();
                                }
                                else {
                                    BindGrpCustServiceGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                                    rgCustomerService_OnGridCreated($find("<%= rgCustomerService.ClientID %>"), '');
                                    if (lnkCustServFilter == "Y") {
                                        $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkGrpCustmFilt").click();
                                    }
                                }

                            }
                            else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                                if (currentUpdatedControl == "") {
                                    currentUpdatedControl = "<%= tblProvidedServices.ClientID %>";
                                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                                }
                                if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                                    BindEmptyProvServGrid();
                                }
                                else {
                                    BindProvServGrid();
                                    if (lnkProvServFilter == "Y") {
                                        $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter").click();
                                    }
                                    rgGrpProvService_OnGridCreated($find("<%= rgGrpProvService.ClientID %>"), '');
                                }
                            }
                            else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPORTLINK") {
                                if (currentUpdatedControl == "") {
                                    currentUpdatedControl = "<%= tblGrpPortalLinks.ClientID %>";
                                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                                }

                                if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                                    BindEmpGrpPortalLinkGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                                }
                                else {
                                    BindGrpPortalLinkGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                                    rgGrpPortalLink_GridCreated($find("<%= rgGrpPortalLink.ClientID %>"), '');
                                    if (lnkPortFilter == "Y") {
                                        $telerik.findElement($find("<%= rgGrpPortalLink.ClientID %>").get_element(), "lnkPortLnkFilter").click();
                                    }
                                }
                            }
                            else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPDOCEBO") {
                                if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                                    BindEmptyDocebousers();
                                }
                                else {
                                    BindDoceboBranchcode();
                                    if (lnkDoceboFilter == "Y") {
                                        $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID %>").get_element(), "lnkDoceboFilter").click();
                                    }
                                    rgSetupDoceboUser_OnGridCreated($find("<%= rgSetupDoceboUser.ClientID %>"), '');
                                }
                            }
                        }
                        else if (result[0].ErrMsg == "NORECORD") {
                            BindEmptyGroupsGrid();
                            $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                            currentUpdatedControl = "";
                            return false;
                        }
                        else {
                            $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                            currentUpdatedControl = "";
                            alert(result[0].ErrMsg);
                        }
                    }
                }

                function GetGrpFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = '';
                    alert(result.get_message());
                }

                function BindEmptyGroupsGrid() {
                    var rgGroups = $find("<%= rgGroups.ClientID %>").get_masterTableView();
                    rgGroups.set_virtualItemCount(0);
                    rgGroups.set_dataSource(new Array());
                    rgGroups.dataBind();
                    $telerik.findControl(document, "rcbGroups").get_inputDomElement().focus();
                }

                function BindSetupGroupsGrid(GrpId) {
                    PageMethods.GetGroupsSel(GrpId, GetgrpSuccess, GetGrpFailure);
                }

                function rgGroups_OnRowDataBound(sender, args) {
                    var rcbGroup = $telerik.findControl(args.get_item().get_element(), "rcbGroup");
                    if (rcbGroup != null) {
                        rcbGroup.set_text(args.get_dataItem()["grp_num"]);
                        rcbGroup.set_value(args.get_dataItem()["grp_id"]);
                    }
                }

                var editgrpid;
                function rgGroups_OnCommand(sender, args) {
                    var ErrorMessage = "";
                    args.set_cancel(true);
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    if (args.get_commandName() == "Edit") {

                        editgrpid = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_id");
                        var grp_num = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_num")
                        $find("<%= rtbGroupNum.ClientID %>").set_value(grp_num);
                        $find("<%= rtbGroupName.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("name"));

                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cobra_admin") == "TPA Administered COBRA") {
                            $find("<%= rcbCobraAdmin.ClientID %>").set_text("TPA Administered COBRA");
                            $find("<%= rcbCobraAdmin.ClientID %>").set_value("T");
                        }
                        else if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cobra_admin") == "Group Administered COBRA") {
                            $find("<%= rcbCobraAdmin.ClientID %>").set_text("Group Administered COBRA");
                            $find("<%= rcbCobraAdmin.ClientID %>").set_value("G");
                        }
                        else if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cobra_admin") == "Outsourced COBRA") {
                            $find("<%= rcbCobraAdmin.ClientID %>").set_text("Outsourced COBRA");
                            $find("<%= rcbCobraAdmin.ClientID %>").set_value("O");
                        }
                        else if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("cobra_admin") == "No COBRA election") {
                            $find("<%= rcbCobraAdmin.ClientID %>").set_text("No COBRA election");
                            $find("<%= rcbCobraAdmin.ClientID %>").set_value("N");
                        }

                        $find("<%= rtbGroupTaxId.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("tax_id"));

                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mpi_c_code") != null) {
                            $find("<%= rtbMPICCode.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mpi_c_code"));
                        }
                        else {
                            $find("<%= rtbMPICCode.ClientID %>").set_value("");
                        }

                        if (sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mbi_grp_num") != null) {
                            $find("<%= rtbMBIGrpnum.ClientID %>").set_value(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("mbi_grp_num"));
                        }
                        else {
                            $find("<%= rtbMBIGrpnum.ClientID %>").set_value("");
                        }
                        document.getElementById("<%= chInsSchoolFlag.ClientID %>").checked = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("school_flag");
                        document.getElementById("<%= chInsK12Flag.ClientID %>").checked = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("k_12_flag");
                        document.getElementById("<%= chInsCorpFlag.ClientID %>").checked = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("corporate_flag");
                        $find("<%= rwGroups.ClientID %>").set_title("Edit Group: " + grp_num);
                        $find("<%= rwGroups.ClientID %>").show();
                        $find("<%= rtbGroupNum.ClientID %>").focus();
                        document.getElementById("<%= hfGrpMode.ClientID %>").value = "UPDATE";
                    }
                    if (args.get_commandName() == "Delete") {
                        editgrpid = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_id");
                        var grpnum = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("grp_num");
                        if (confirm("Are you sure you want to delete this Group - " + grpnum + "?")) {
                            document.getElementById("<%= hfGrpMode.ClientID %>").value = "DELETE";
                            if (currentUpdatedControl == "") {
                                currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                                $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            }
                            PageMethods.InsertUpdDelGroups("DELETE", "", "", "", "", "", "", "", "", "", "", editgrpid, GetGrpInsertSuccess, GetGrpInsertFailure);
                        }
                    }

                }


                function ibSave_OnClientClick(sender, args) {
                    if (!Page_ClientValidate("vgGroup")) {
                        return false;
                    }
                    else {
                        var GrpNum = $find("<%= rtbGroupNum.ClientID %>").get_value().toUpperCase();
                        var name = $find("<%= rtbGroupName.ClientID %>").get_value().toUpperCase();
                        var CobraAdmin = $find("<%= rcbCobraAdmin.ClientID %>").get_value();
                        var TaxId = $find("<%= rtbGroupTaxId.ClientID %>").get_value();
                        var MPIcCode = $find("<%= rtbMPICCode.ClientID %>").get_value();
                        var MBIGrpNum = $find("<%= rtbMBIGrpnum.ClientID %>").get_value();
                        var SchoolFlag = (document.getElementById("<%=chInsSchoolFlag.ClientID %>").checked == true) ? "Y" : "N";
                        var K12Flag = (document.getElementById("<%=chInsK12Flag.ClientID %>").checked == true) ? "Y" : "N";
                        var Corporate = (document.getElementById("<%=chInsCorpFlag.ClientID %>").checked == true) ? "Y" : "N";

                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        if (document.getElementById("<%= hfGrpMode.ClientID %>").value == "INSERT") {
                            PageMethods.InsertUpdDelGroups("INSERT", GrpNum, name, CobraAdmin, TaxId, SchoolFlag, K12Flag, Corporate, MPIcCode, MBIGrpNum, "", 0, GetGrpInsertSuccess, GetGrpInsertFailure);
                        }
                        else if (document.getElementById("<%= hfGrpMode.ClientID %>").value == "UPDATE") {
                            PageMethods.InsertUpdDelGroups("UPDATE", GrpNum, name, CobraAdmin, TaxId, SchoolFlag, K12Flag, Corporate, MPIcCode, MBIGrpNum, editgrpid, 0, GetGrpInsertSuccess, GetGrpInsertFailure);
                        }

                        return false;
                    }

                }

                function ibCancel_OnClientClick(sender, args) {
                    $find("<%= rwGroups.ClientID %>").Close();
                }

                function GetGrpInsertSuccess(result) {
                    if (result.split("|")[0] != "ERROR") {
                        if (document.getElementById("<%= hfGrpMode.ClientID %>").value != "DELETE") {
                            var grpid = result.split("|")[1];
                            $find("<%= rwGroups.ClientID %>").Close();
                            document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = grpid;
                            PageMethods.GetGroupsSel(grpid, GetgrpSuccess, GetGrpFailure);
                        } else {
                            BindEmptyGroupsGrid();
                            $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                            currentUpdatedControl = "";
                        }
                        document.getElementById("<%= hfGrpMode.ClientID %>").value = "";
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }


                function GetGrpInsertFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());

                }

                //------------------------------ Group Dropdown Webservice events starts-------------------------------------------------// 
                function rcbGrp_OnClientItemsRequesting(sender, args) {
                    sender.trackChanges();
                    args.get_context()["matchStr"] = sender.get_text();
                    args.get_context()["grpUniversity"] = "N";
                    args.get_context()["Corporate"] = "N";
                }


                function rcbGrp_OnClientKeyPressing(sender, args) {
                    if (sender.get_highlightedItem() != null) {
                        if (args.get_domEvent().keyCode == "9") {
                            sender.set_text(sender.get_highlightedItem().get_attributes().getAttribute("grpnum"));
                            sender.commitChanges();
                        }
                    }
                }

                function rcbGrp_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = sender.get_value();
                        ucExecuteNote();
                        if ($telerik.findElement($find("<%= rgRepLocation.ClientID%>").get_element(), "lnkRptShowFilter").innerHTML = "Hide Filter")
                            $telerik.findElement($find("<%= rgRepLocation.ClientID%>").get_element(), "lnkRptShowFilter").click();
                        if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPADDRESS") {
                            if ($telerik.findElement($find("<%= rgAddress.ClientID%>").get_element(), "lnkAddShowFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgAddress.ClientID%>").get_element(), "lnkAddShowFilter").click();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCONTACT") {
                            if ($telerik.findElement($find("<%= rgContacts.ClientID%>").get_element(), "lnkContactLnkFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgContacts.ClientID%>").get_element(), "lnkContactLnkFilter").click();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPALTKEYS") {
                            if ($telerik.findElement($find("<%= rgAltKeys.ClientID%>").get_element(), "lnkAltKeyFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgAltKeys.ClientID%>").get_element(), "lnkAltKeyFilter").click();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCUSTSERV") {
                            if ($telerik.findElement($find("<%= rgCustomerService.ClientID%>").get_element(), "lnkGrpCustmFilt").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgCustomerService.ClientID%>").get_element(), "lnkGrpCustmFilt").click();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                            if ($telerik.findElement($find("<%= rgGrpProvService.ClientID%>").get_element(), "lnkRptFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgGrpProvService.ClientID%>").get_element(), "lnkRptFilter").click();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPORTLINK") {
                            if ($telerik.findElement($find("<%= rgGrpPortalLink.ClientID%>").get_element(), "lnkPortLnkFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgGrpPortalLink.ClientID%>").get_element(), "lnkPortLnkFilter").click();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPDOCEBO") {
                            if ($telerik.findElement($find("<%= rgSetupDoceboUser.ClientID%>").get_element(), "lnkDoceboFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID%>").get_element(), "lnkDoceboFilter").click();
                        }
                        BindDoceboBranchcode();
                    }
                    else {
                        document.getElementById("<%= hfSelectedGrpId.ClientID %>").value = "";
                        BindEmptyGroupsGrid();
                        BindEmptyRepLocGrid();
                        BindEmptyDocebousers();
                    }
                }

                function ucExecuteNote() {
                    wsBackStage.GetExecuteNotesQuery("GRP_ID", document.getElementById("<%= hfSelectedGrpId.ClientID %>").value, "", "", "", "", "", "Y", "", getExecuteNoteSuccess, getExecuteNoteFailure);
                }

                function getExecuteNoteSuccess(dataValues) {
                    document.getElementById("<%= hfExecuteCount.ClientID %>").value = dataValues[0].ErrMsg
                    ucExecuteNoteReturn();
                }

                function getExecuteNoteFailure(result) {
                    alert(result.get_message());
                }

                function rcbGrp_OnClientDropDownOpening(sender, args) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            args.set_cancel(true);
                        }
                    }
                }

                function rcbGrp_OnClientSelectedIndexChanging(sender, args) {
                    if (args.get_item() != null) {
                        args.get_item().set_text(args.get_item().get_attributes().getAttribute("grpnum"));
                    }
                }


                function rcbGrp_OnClientItemsRequested(sender, args) {

                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                //item.select();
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }

                //Function used to check whether the Group can be school or Corporate
                function chInsSchoolFlag_Onclick(sender) {
                    var chInsK12Flag = document.getElementById("<%= chInsK12Flag.ClientID %>");
                    var chInsCorpFlag = document.getElementById("<%= chInsCorpFlag.ClientID %>");

                    if (sender.checked) {
                        if (chInsCorpFlag.checked) {
                            //  alert("Please select School or Corporate");
                            chInsCorpFlag.checked = false;
                            //chInsK12Flag.checked = false;
                        }
                    }

                    if (!sender.checked) {
                        if (chInsK12Flag.checked) {
                            sender.checked = true;
                        }
                    }

                }

                function chInsCorpFlag_Onclick(sender) {
                    var chInsK12Flag = document.getElementById("<%= chInsK12Flag.ClientID %>");
                    var chInsSchoolFlag = document.getElementById("<%= chInsSchoolFlag.ClientID %>");

                    if (sender.checked) {
                        if (chInsSchoolFlag.checked) {
                            //  alert("Please select School or Corporate");
                            chInsSchoolFlag.checked = false;
                        }

                        if (chInsK12Flag.checked)
                            chInsK12Flag.checked = false;
                    }
                }

                //Function used to check whether if the Group select K-12 flag can also select School Flag

                function chInsK12Flag_Onclick(sender) {

                    var chInsCorpFlag = document.getElementById("<%= chInsCorpFlag.ClientID %>");
                    var chInsSchoolFlag = document.getElementById("<%= chInsSchoolFlag.ClientID %>");

                    if (sender.checked == true) {
                        if (!chInsSchoolFlag.checked) {
                            //  alert("Please select School");                      
                            chInsSchoolFlag.checked = true;
                        }
                        if (chInsCorpFlag.checked) {
                            //  alert("K-12 Categories can be selected only for School");
                            chInsCorpFlag.checked = false;
                        }
                    }
                }
                //-----------------------------Groups Grid Ends---------------------------------------------------------------------------------------------------------------//

                //--------------------------------------------------Reporting Locations Grid Starts---------------------------------------------------------------------------//

                var mode;
                var tabGridHt;
                var RepLocGridHt;

                function rgRepLocation_GridCreated(sender, args) {
                    var rgRepLocation = $find("<%= rgRepLocation.ClientID %>");

                    if ($find("<%= rtsGroupModule.ClientID %>") != null) {
                        var TabHt = $find("<%= rtsGroupModule.ClientID %>").get_element().clientHeight;
                        var GroupHt = document.getElementById("<%= tblrgGroups.ClientID %>").clientHeight;
                        tabGridHt = ((browserWinHeight - GroupHt) - TabHt) * 0.20;
                        RepLocGridHt = (((browserWinHeight - GroupHt) - TabHt) - tabGridHt) * 0.25;

                        if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCONTACT") {
                            tabGridHt = ((browserWinHeight - GroupHt) - TabHt) * 0.18;
                            RepLocGridHt = (((browserWinHeight - GroupHt) - TabHt) - tabGridHt) * 0.18;
                        }
                        var scrollArea = rgRepLocation.GridDataDiv;
                        var dataHeight = rgRepLocation.get_masterTableView().get_element().clientHeight;

                        if (scrollArea != null) {
                            if (RepLocGridHt > dataHeight) {
                                scrollArea.style.height = dataHeight + 17 + "px";
                            }
                            else {
                                scrollArea.style.height = RepLocGridHt + "px";
                            }
                        }
                        if (rgRepLocation.get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = rgRepLocation.get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function imgAddRepLocRecord_OnClientClick(sender) {
                    var alertFlag = "N";
                    if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a group or save if this is a new group");
                        alertFlag = "Y";
                        return false;
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            alertFlag = "Y";
                            return false;
                        }
                    }

                    if (alertFlag == "N") {
                        mode = "INSERT";
                        $find("<%= rtbRepLocation.ClientID %>").set_value("");
                        $find("<%= rtbRepLocDescription.ClientID %>").set_value("");
                        document.getElementById("<%= cbRepLocBill.ClientID %>").checked = true;
                        document.getElementById("<%= hfRepLocBranchOf.ClientID %>").value = "";
                        $find("<%= rcbRepLocBranchOf.ClientID%>").clearItems();
                        $find("<%= rcbRepLocBranchOf.ClientID %>").set_value("");
                        $find("<%= rcbRepLocBranchOf.ClientID %>").set_text("");
                        document.getElementById("<%= cbRepLocRteBrk.ClientID %>").checked = true;
                        document.getElementById("<%= cbCensusByDept.ClientID %>").checked = true;
                        document.getElementById("<%= cbRepLocCenBrk.ClientID %>").checked = false;
                        document.getElementById("<%= cbRepLocDeptSum.ClientID %>").checked = false;
                        document.getElementById("<%= cbRepLocShowAdj.ClientID %>").checked = true;
                        $find("<%= rtbRepLocInterfacePtyNum.ClientID %>").set_value("");
                        document.getElementById("<%= cbRepLocCobra.ClientID %>").checked = false;
                        document.getElementById("<%= cbRepLocViewInPortal.ClientID %>").checked = true;
                        $find("<%= rdpRepLocBalanceFwdDt.ClientID %>").set_selectedDate(null);
                        $find("<%= rntbRepLocBalFwdAdjAmt.ClientID %>").set_value(".00");
                        $find("<%= rntbRepLocBalFwdEndDay.ClientID %>").set_value("");
                        document.getElementById("<%= hfRepLocBillLocation.ClientID %>").value = "";
                        $find("<%= rcbRepLocBillLocation.ClientID%>").clearItems();
                        $find("<%= rcbRepLocBillLocation.ClientID %>").set_value("");
                        $find("<%= rcbRepLocBillLocation.ClientID %>").set_text("");
                        var GrpNum = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems(0)[0].getDataKeyValue("grp_num");
                        $find("<%= rwRepLocation.ClientID %>").set_title("Add Benefit Billing Location - " + GrpNum);
                        $find("<%= rwRepLocation.ClientID %>").show();
                        $find("<%= rtbRepLocation.ClientID %>").focus();
                        $find("<%= rcbCompanyName.ClientID%>").clearItems();
                        $find("<%= rcbCompanyName.ClientID %>").clearSelection();
                        return false;
                    } else {
                        alertFlag = "N";
                        return false;
                    }
                }

                function BindEmptyRepLocGrid() {
                    var rgRepLocation = $find("<%= rgRepLocation.ClientID %>").get_masterTableView();
                    rgRepLocation.set_virtualItemCount(0);
                    rgRepLocation.set_dataSource(new Array());
                    rgRepLocation.dataBind();
                    rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                }

                function BindRepLocGrid() {
                    var masterTableView = $find("<%= rgRepLocation.ClientID %>").get_masterTableView();
                    PageMethods.GetRepLocSel(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value, masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), GetRepLocSuccess, GetRepLocFailure);
                }

                function GetRepLocSuccess(result) {
                    var rgRepLocation = $find("<%= rgRepLocation.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgRepLocation.clearSelectedItems();
                        rgRepLocation.set_virtualItemCount(result[0].RowCount);
                        rgRepLocation.set_dataSource(result);
                        rgRepLocation.dataBind();

                        if (selFirstItemRepLoc == "Y") {
                            selFirstItemRepLoc = "N";
                            rgRepLocation.selectItem(rgRepLocation.get_dataItems()[0].get_element());
                        }
                        if (document.getElementById("<%= hfRepLocId.ClientID %>").value != "") {
                            if (document.getElementById("<%= hfSelAttRepLocID.ClientID%>").value == "") {
                                document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                            }
                        }
                        else {
                            selFirstItemRepLoc = "N";
                            rgRepLocation.selectItem(rgRepLocation.get_dataItems()[0].get_element());
                        }



                        rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');

                    //                    if (selFirstItemRepLoc == "Y")
                    //                        rgRepLocation.selectItem(rgRepLocation.get_dataItems()[0].get_element());
                    //                    else {
                    //                        if (document.getElementById("<%= hfRepLocId.ClientID %>").value != "") {
                    //                            rgRepLocation.selectItem(rgRepLocation.get_dataItems()[0].get_element());
                    //                            document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                        //                        }
                        //                        selFirstItemRepLoc = "Y";
                        //                    }

                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyRepLocGrid();
                        rgRepLocation.clearSelectedItems();
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPADDRESS") {
                            BindEmptyAddressGrid();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCONTACT") {
                            BindEmptyGrpContactGrid();
                        }
                        else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPALTKEYS") {
                            BindEmptyGrpAltKeyGrid();
                        }
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result[0].ErrMsg);
                    }
                    return false;
                }

                function GetRepLocFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }

                function rtbReplocCancel_OnClientClicked(sender, args) {
                    $find("<%= rwRepLocation.ClientID %>").close();
                }

                function rtbRepLocInterfacePtyNum_OnBlur(sender, args) {
                    if (InterPtyNumChange != null) {
                        IntPtyNumOvrWrt = "Y";
                    }
                }

                function rtbRepLocInterfacePtyNum_OnValueChanging(sender, args) {
                    InterPtyNumChange = sender.get_value();
                }


                function rtbReplocSave_OnClientClicked(sender, args) {
                    var LocCode = $find("<%= rtbRepLocation.ClientID %>").get_value();
                    var desc = $find("<%= rtbRepLocDescription.ClientID %>").get_value();
                    var balfwddt = '';

                    if ($find("<%= rdpRepLocBalanceFwdDt.ClientID %>").get_selectedDate() != null) {
                        balfwddt = $find("<%= rdpRepLocBalanceFwdDt.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }

                    var balfwdadjamt = $find("<%= rntbRepLocBalFwdAdjAmt.ClientID %>").get_value();
                    var balfwdendday = $find("<%= rntbRepLocBalFwdEndDay.ClientID %>").get_value();
                    var BillRepLoc = document.getElementById("<%=hfRepLocBillLocation.ClientID %>").value;
                    var intptynum = $find("<%= rtbRepLocInterfacePtyNum.ClientID %>").get_value();
                    var ParentRepLoc = document.getElementById("<%=hfRepLocBranchOf.ClientID %>").value;
                    var GrpId = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                    var billable = (document.getElementById("<%=cbRepLocBill.ClientID %>").checked == true) ? "Y" : "N";
                    var ratebrk = (document.getElementById("<%=cbRepLocRteBrk.ClientID %>").checked == true) ? "Y" : "N";
                    var cenbrk = (document.getElementById("<%=cbRepLocCenBrk.ClientID %>").checked == true) ? "Y" : "N";
                    var deptsum = (document.getElementById("<%=cbRepLocDeptSum.ClientID %>").checked == true) ? "Y" : "N";
                    var showadj = (document.getElementById("<%=cbRepLocShowAdj.ClientID %>").checked == true) ? "Y" : "N";
                    var cobra = (document.getElementById("<%=cbRepLocCobra.ClientID %>").checked == true) ? "Y" : "N";
                    var portal = (document.getElementById("<%=cbRepLocViewInPortal.ClientID %>").checked == true) ? "Y" : "N";
                    var compId = document.getElementById("<%=hfCompanyId.ClientID%>").value;
                    var cens_by_dept = (document.getElementById("<%=cbCensusByDept.ClientID %>").checked == true) ? "Y" : "N";
                    var cli_dep_flag = "N";
                    if (mode == "INSERT") {
                        editedreplocid = "";
                    }

                    if (!Page_ClientValidate("vgReportLocation")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        if (mode == "UPDATE") {
                            //Condition to check when user select same location as parent
                            if (ParentRepLoc != "") {
                                if (ParentRepLoc == editedreplocid) {
                                    alert("The parent can not be the same as the current location");
                                    return false;
                                }
                            }

                            //Condition to check when user select same location as Bill Location
                            if (cobra == "Y") {
                                if (BillRepLoc != "") {
                                    if (BillRepLoc == editedreplocid) {
                                        alert("The Bill Rep Loc can not be the same as the current location");
                                        return false;
                                    }
                                }
                            }

                            if (IntPtyNumOvrWrt == "Y") {
                                PageMethods.validate_interface_pty_num(editedreplocid, ValidatPtyNumSuccess, ValidatPtyNumFailure);
                                function ValidatPtyNumSuccess(result) {
                                    if (result == "SUCCESS") {
                                        IntPtyNumOvrWrt = "N";
                                        currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                                        PageMethods.InsertUpdDelReportingLoc(mode, LocCode, desc, billable, ParentRepLoc, ratebrk, cenbrk, deptsum, showadj, intptynum, cobra, portal, balfwddt, balfwdadjamt, balfwdendday, BillRepLoc, GrpId, editedreplocid, 0, compId, cli_dep_flag, cens_by_dept,  RepLocInsertSuccess, RepLocInsertFailure);
                                    }
                                    else {
                                        alert(result);
                                        IntPtyNumOvrWrt = "N";
                                        return false;
                                    }
                                }
                            }
                            else {
                                if (currentUpdatedControl == "") {
                                    currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                                }
                                PageMethods.InsertUpdDelReportingLoc(mode, LocCode, desc, billable, ParentRepLoc, ratebrk, cenbrk, deptsum, showadj, intptynum, cobra, portal, balfwddt, balfwdadjamt, balfwdendday, BillRepLoc, GrpId, editedreplocid, 0, compId, cli_dep_flag, cens_by_dept, RepLocInsertSuccess, RepLocInsertFailure);
                            }
                        }
                        else {
                            if (currentUpdatedControl == "") {
                                currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                                $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            }
                            PageMethods.InsertUpdDelReportingLoc(mode, LocCode, desc, billable, ParentRepLoc, ratebrk, cenbrk, deptsum, showadj, intptynum, cobra, portal, balfwddt, balfwdadjamt, balfwdendday, BillRepLoc, GrpId, editedreplocid, 0, compId, cli_dep_flag, cens_by_dept, RepLocInsertSuccess, RepLocInsertFailure);
                        }
                    }
                    return false;
                }

                function ValidatPtyNumFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function RepLocInsertSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (mode == "DELETE") {
                            document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                        }
                        else
                            document.getElementById("<%= hfRepLocId.ClientID %>").value = result.split("|")[1];
                        mode = "";

                        $find("<%= rwRepLocation.ClientID %>").close();
                        selFirstItemRepLoc = "Y";
                        BindRepLocGrid();
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                    }
                    else if (result.split("|")[0] == "ERROR") {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[0]);
                    }

                    return false;
                }


                function RepLocInsertFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }

                function rcbRepLocBranchOf_OnClientItemsRequested(sender, args) {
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
                                sender.get_items().clear();
                                sender.hideDropDown();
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

                function rcbRepLocBranchOf_OnClientItemsRequesting(sender, args) {
                    args.get_context()["BillFlag"] = "N";
                    args.get_context()["GrpID"] = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                }

                function rcbRepLocBillLocation_OnClientItemsRequesting(sender, args) {
                    args.get_context()["BillFlag"] = "Y";
                    args.get_context()["GrpID"] = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                }
                function rcbCompanyName_OnClientItemsRequesting(sender, args) {
                    args.get_context()["matchStr"] = sender.get_text();
                }


                var editedreplocid;
                function rgRepLocation_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    var editedIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Edit") {
                        mode = "UPDATE";
                        editedreplocid = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_id"];
                        var branchreploccode = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["parent_rep_loc_code"];
                        var intrptynum = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["interface_pty_num"];
                        var balfwddt = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["balance_forward_date"];
                        var balfwdadjamt = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["balance_forward_adj_amt"];
                        var balfwdcurmnthday = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["bal_fwd_curr_month_day"];
                        var billreploccode = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["bill_rep_loc_code"];
                        var balfrwddate = new Date(balfwddt);
                        var cmpname = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["company_name"];
                        document.getElementById("<%=hfCompanyId.ClientID %>").value = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["adh_inv_comp_id"];
                        $find("<%= rtbRepLocation.ClientID %>").set_value($find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_code"]);
                        $find("<%= rtbRepLocDescription.ClientID %>").set_value($find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["description"]);
                        document.getElementById("<%= cbRepLocBill.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["billable_flag"];
                        document.getElementById("<%= cbRepLocRteBrk.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["bil_rate_break"];
                        document.getElementById("<%= cbCensusByDept.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["bil_census_by_client_dept_flag"];
                        document.getElementById("<%= cbRepLocCenBrk.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["bil_census_break"];
                        document.getElementById("<%= cbRepLocDeptSum.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_summary_flag"];
                        document.getElementById("<%= cbRepLocShowAdj.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["show_adj_details_flag"];
                        document.getElementById("<%= cbRepLocCobra.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["cobra_flag"];
                        document.getElementById("<%= cbRepLocViewInPortal.ClientID %>").checked = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["portal_view_flag"];

                        if ($find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["parent_rep_loc_id"] != null) {
                            document.getElementById("<%= hfRepLocBranchOf.ClientID %>").value = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["parent_rep_loc_id"];
                        }
                        else {
                            document.getElementById("<%= hfRepLocBranchOf.ClientID %>").value = "";
                        }

                        if ($find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["bill_rep_loc_id"] != null) {
                            document.getElementById("<%= hfRepLocBillLocation.ClientID %>").value = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["bill_rep_loc_id"];
                        }
                        else {
                            document.getElementById("<%= hfRepLocBillLocation.ClientID %>").value = "";
                        }
                        $find("<%= rcbRepLocBranchOf.ClientID%>").clearItems();
                        $find("<%= rcbRepLocBranchOf.ClientID %>").clearSelection();
                        if (branchreploccode != null) {
                            $find("<%= rcbRepLocBranchOf.ClientID %>").set_text(branchreploccode);
                        }
                        else {
                            $find("<%= rcbRepLocBranchOf.ClientID %>").set_text("");

                        }


                        if (intrptynum != null) {
                            $find("<%= rtbRepLocInterfacePtyNum.ClientID %>").set_value(intrptynum);
                        }
                        else {
                            $find("<%= rtbRepLocInterfacePtyNum.ClientID %>").set_value("");
                        }
                        if (balfwddt != null) {
                            $find("<%= rdpRepLocBalanceFwdDt.ClientID %>").set_selectedDate(balfrwddate);
                        }
                        else {
                            $find("<%= rdpRepLocBalanceFwdDt.ClientID %>").set_selectedDate(null);
                        }

                        if (balfwdadjamt != null) {
                            $find("<%= rntbRepLocBalFwdAdjAmt.ClientID %>").set_value(balfwdadjamt);
                        }
                        else {
                            $find("<%= rntbRepLocBalFwdAdjAmt.ClientID %>").set_value("");
                        }

                        if (balfwdcurmnthday != null) {
                            $find("<%= rntbRepLocBalFwdEndDay.ClientID %>").set_value(balfwdcurmnthday);
                        }
                        else {
                            $find("<%= rntbRepLocBalFwdEndDay.ClientID %>").set_value("");
                        }

                        $find("<%= rcbRepLocBillLocation.ClientID%>").clearItems();
                        $find("<%= rcbRepLocBillLocation.ClientID %>").clearSelection();
                        if (billreploccode != null) {
                            $find("<%= rcbRepLocBillLocation.ClientID %>").set_text(billreploccode);
                        }
                        else {
                            $find("<%= rcbRepLocBillLocation.ClientID %>").set_text("");
                        }
                        $find("<%= rwRepLocation.ClientID %>").set_title("Edit Reporting Location- " + $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_code"]);
                        var selectedItemIndex = '';
                        if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            selectedItemIndex = $find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        }

                        if (selectedItemIndex != editedIndex) {
                            $find("<%= rgRepLocation.ClientID %>").get_masterTableView().clearSelectedItems();
                            document.getElementById("<%= hfRepLocMode.ClientID %>").value = "EDIT"
                            $find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems()[editedIndex].set_selected(true);
                        }
                        else {
                            showRepLocationWindow();
                            $find("<%= rtbRepLocation.ClientID %>").focus();
                        }
                        if (cmpname == null) {
                            $find("<%= rcbCompanyName.ClientID%>").clearItems();
                            $find("<%= rcbCompanyName.ClientID%>").clearSelection();
                        }
                        else {

                            $find("<%= rcbCompanyName.ClientID %>").set_text(cmpname);
                            $find("<%= rcbCompanyName.ClientID %>").disable();
                        }
                    }

                    if (args.get_commandName() == "Delete") {
                        editedreplocid = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_id"];
                        var loccode = $find("rgRepLocation").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["rep_loc_code"];
                        if (confirm("Are you sure you want to delete the Reporting Location - " + loccode + "?")) {
                            currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            mode = "DELETE";
                            PageMethods.InsertUpdDelReportingLoc(mode, "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", "", editedreplocid, "","","", RepLocInsertSuccess, RepLocInsertFailure);
                            args.set_cancel(true);
                        }
                    }
                    if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter" || args.get_commandName() == "Page" || args.get_commandName() == "PageSize") {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value != "") {
                            currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            BindRepLocGrid();
                        }
                        else {
                            BindEmptyRepLocGrid();
                        }

                    }
                }

                function showRepLocationWindow() {
                    $find("<%= rwRepLocation.ClientID %>").show();
                    document.getElementById("<%= hfRepLocMode.ClientID %>").value = "";
                }

                function rwRepLocation_OnClientClose(sender, args) {
                    document.getElementById("<%=hfCompanyId.ClientID %>").value = "";
                    $find("<%= rcbCompanyName.ClientID %>").enable();
                }

                function rgRepLocation_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfRepLocId.ClientID %>").value == args.get_item().get_dataItem().rep_loc_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                        selFirstItemRepLoc = "N";
                    //                    document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                    }

                    if (args.get_item().findElement("imgRepAttachment") != null) {
                        args.get_item().findElement("imgRepAttachment").setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                    }
                }

                function rgRepLocation_OnRowSelected(sender, args) {
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                    }
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPADDRESS") {
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        BindAddressGrid();
                        if (lnkAddFilter == "Y") {
                            if ($telerik.findElement($find("<%= rgAddress.ClientID%>").get_element(), "lnkAddShowFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgAddress.ClientID %>").get_element(), "lnkAddShowFilter").click();
                        }
                        rgAddress_GridCreated($find("<%= rgAddress.ClientID %>"), '');
                        rgRepLocation_GridCreated($find("<%= rgRepLocation.ClientID %>"), '');
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPCONTACT") {
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        BindGrpContactGrid();
                        if (lnkConFilter == "Y") {
                            if ($telerik.findElement($find("<%= rgContacts.ClientID%>").get_element(), "lnkContactLnkFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContactLnkFilter").click();
                        }
                        rgContacts_GridCreated($find("<%= rgContacts.ClientID %>"), '');
                        rgContactsInfo_GridCreated($find("<%= rgContactsInfo.ClientID %>"), '');
                    }
                    else if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPALTKEYS") {
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        BindGrpAltKeyGrid();
                        rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                        if (lnkAltKeyFilter == "Y") {
                            if ($telerik.findElement($find("<%= rgAltKeys.ClientID%>").get_element(), "lnkAltKeyFilter").innerHTML = "Hide Filter")
                                $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyFilter").click();
                        }
                        rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        if (document.getElementById("<%= hfRepLocMode.ClientID %>").value == "EDIT") {
                            showRepLocationWindow();
                        }
                    }
                }


                function rcbRepLocBranchOf_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfRepLocBranchOf.ClientID %>").value = sender.get_selectedItem().get_value();
                        sender.set_value(sender.get_selectedItem().get_value());
                    }
                    else {
                        document.getElementById("<%=hfRepLocBranchOf.ClientID %>").value = "";
                    }
                }

                function rcbRepLocBranchOf_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfRepLocBranchOf.ClientID %>").value = "";
                    }
                }

                function rcbRepLocBillLocation_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfRepLocBillLocation.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                    else {
                        document.getElementById("<%=hfRepLocBillLocation.ClientID %>").value = "";
                    }
                }

                function rcbRepLocBillLocation_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfRepLocBillLocation.ClientID %>").value = "";
                    }
                }

                function rcbCompanyName_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfCompanyId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                    else {
                        document.getElementById("<%=hfCompanyId.ClientID %>").value = "";
                    }
                }
                function rcbCompanyName_OnClientDropDownClosed(sender, args) {
                    if (sender.get_value() == "") {
                        document.getElementById("<%=hfCompanyId.ClientID %>").value = "";
                    }
                }
                // Function to restrict COBRA Flag selection when group does not select TPA Administred COBRA election  

                function cbRepLocCobra_Onclick(sender) {
                    if (sender.checked) {
                        if ($find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems()[0].getDataKeyValue("cobra_admin") != "TPA Administered COBRA") {
                            sender.checked = false;
                            alert("Only for group with TPA administered election, you can set COBRA for a location");
                            return false;
                        }
                    }
                    else {
                        $find("<%= rcbRepLocBillLocation.ClientID %>").set_value("");
                        $find("<%= rcbRepLocBillLocation.ClientID %>").set_text("");
                    }
                }


                function ClearRepLocFilter() {
                    var rgRepLocation = $find("<%= rgRepLocation.ClientID %>");
                    var filterRow = $telerik.$(rgRepLocation.get_element()).find(".rgFilterRow");
                    var Location = $telerik.findElement(filterRow[0], "rep_loc_code");
                    var Description = $telerik.findElement(filterRow[0], "description");
                    var Bill = $telerik.findControl(filterRow[0], "rcbBillFlg");
                    var Branchof = $telerik.findElement(filterRow[0], "BranchOf");
                    var RteBrk = $telerik.findControl(filterRow[0], "rcbRteBrkFlg");
                    var CenBrk = $telerik.findControl(filterRow[0], "rcbCenBrkFlg");
                    var DeptSum = $telerik.findControl(filterRow[0], "rcbDeptSumFlg");
                    var ShowAdj = $telerik.findControl(filterRow[0], "rcbShowAdjFlg");
                    var IntPtyNum = $telerik.findElement(filterRow[0], "InterfacePtyNum");
                    var cobra = $telerik.findControl(filterRow[0], "rcbCobraFlag");
                    var Portal = $telerik.findControl(filterRow[0], "rcbPortalFlag");
                    var BalFwdDt = $telerik.findControl(filterRow[0], "BalFwdDt");
                    var BalFwdAdjAmt = $telerik.findElement(filterRow[0], "BalFwdAdjAmt");
                    var BalFwdEndDay = $telerik.findElement(filterRow[0], "BalFwdEndDay");
                    var BillLocation = $telerik.findElement(filterRow[0], "BillLocation");
                    var CompanyName = $telerik.findElement(filterRow[0], "CompanyName");
                    var DoceboBranchCode = $telerik.findElement(filterRow[0], "docebo_branch_code");
                    rgRepLocation.get_masterTableView().get_filterExpressions().clear();

                    if (Location.value != "" || Description.value != "" || Bill.get_value() != "All" || Branchof.value != "" || RteBrk.get_value() != "All" || CenBrk.get_value() != "All" || DeptSum.get_value() != "All" ||
                        ShowAdj.get_value() != "All" || IntPtyNum.value != "" || cobra.get_value() != "All" || Portal.get_value() != "All" || BalFwdDt.get_selectedDate() != null || BalFwdAdjAmt.value != "" ||
                        BalFwdEndDay.value != "" || BillLocation.value != "" || CompanyName.value != "" || DoceboBranchCode.value != "") {
                        BindRepLocGrid();
                    }

                    Location.value = "";
                    Description.value = "";

                    if (Bill.get_value() != "All")
                        Bill.findItemByText("All").select();
                    Branchof.value = "";

                    if (RteBrk.get_value() != "All")
                        RteBrk.findItemByText("All").select();

                    if (CenBrk.get_value() != "All")
                        CenBrk.findItemByText("All").select();

                    if (DeptSum.get_value() != "All")
                        DeptSum.findItemByText("All").select();

                    if (ShowAdj.get_value() != "All")
                        ShowAdj.findItemByText("All").select();

                    IntPtyNum.value = "";

                    if (cobra.get_value() != "All")
                        cobra.findItemByText("All").select();

                    if (Portal.get_value() != "All")
                        Portal.findItemByText("All").select();

                    BalFwdDt.set_selectedDate("");
                    BalFwdAdjAmt.value = "";
                    BalFwdEndDay.value = "";
                    BillLocation.value = "";
                    CompanyName.value = "";
                    DoceboBranchCode.value = "";
                    return false;
                }

                function lnkRptClearFilter_OnClientClick(sender) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    else {
                        ClearRepLocFilter();
                        return false;
                    }
                }

                function lnkRptShowFilter_OnClientClick(sender) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == "") {
                            alert("Please select Group");
                            return false;
                        }
                        else {
                            $find('<%=rgRepLocation.ClientID %>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgRepLocation.ClientID %>").get_element(), "lnkRptClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find('<%=rgRepLocation.ClientID %>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgRepLocation.ClientID %>").get_element(), "lnkRptClearFilter").style.display = "none";
                        ClearRepLocFilter();
                    }
                    return false;

                }

                function imgeRepLocRefresh_OnClientClick(sender) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblSetupGroup.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == "") {
                        BindEmptyRepLocGrid()
                    } else {
                        BindRepLocGrid();
                    }
                    return false;

                }

                function imgAttach_OnClientClick(sender) {
                    var rgGroups = $find("<%= rgGroups.ClientID%>").get_masterTableView();
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>").get_masterTableView();
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    if (rgGroups.get_dataItems().length > 0) {
                        BindEmptyAttachment();
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfGrpId").value = rgGroups.get_dataItems(0)[0].getDataKeyValue("grp_id");
                        document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "GRP_ID";
                        document.getElementById("<%= ucClientAttachments.ClientID %>_hfShowHierarchy").value = "N";
                        $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                        GetBindAttachments();
                    }
                    else {
                        alert("Please select a group or save if this is a new group");
                    }
                    return false;
                }

                function imgRepAttachment_OnClientClick(sender) {
                    if ($find("<%= rtsGroupModule.ClientID %>").get_selectedTab().get_value() == "GRPPROVSERV") {
                        var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>").get_masterTableView();
                        var ProvServGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel Provided Service Changes");
                            return false;
                        }
                    }
                    var rowindex = sender.getAttribute("RowIndex");
                    var rgRepLocation = $find("<%= rgRepLocation.ClientID%>").get_masterTableView();
                    if (rgRepLocation.get_selectedItems()[0].get_itemIndex() != rowindex) {
                        if (rgRepLocation.get_dataItems().length > 0) {
                            rgRepLocation.selectItem(rowindex);
                        }
                    }
                    BindEmptyAttachment();
                    var rep_loc_id = rgRepLocation.get_dataItems()[sender.getAttribute("RowIndex")].getDataKeyValue("rep_loc_id");
                    document.getElementById("<%= hfSelAttRepLocID.ClientID%>").value = rgRepLocation.get_dataItems()[sender.getAttribute("RowIndex")].getDataKeyValue("rep_loc_id");
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = rep_loc_id;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfReplocid").value = rep_loc_id;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "REP_LOC_ID";
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }

                function ucAttachmentClose() {
                    document.getElementById("<%= hfSelAttRepLocID.ClientID%>").value = "";
                    document.getElementById("<%= hfRepLocId.ClientID %>").value = "";
                }
                //-----------------------------------------------------------Address Grid Starts----------------------------------------------------------------------//

                var AddressType = "";

                function BindEmptyAddressGrid() {
                    var rgAddress = $find("<%= rgAddress.ClientID %>").get_masterTableView();
                    rgAddress.set_virtualItemCount(0);
                    rgAddress.set_dataSource(new Array());
                    rgAddress.dataBind();
                    rgAddress_GridCreated($find("<%= rgAddress.ClientID %>"), '');
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function rgAddress_GridCreated(sender, args) {
                    var decideHt = browserWinHeight - tabGridHt;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        if (120 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "115px";
                        }
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("<%= rgAddress.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgAddress.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function BindAddressGrid() {
                    var rgAddress = $find("<%= rgAddress.ClientID %>").get_masterTableView();
                    setTimeout(function () {
                        PageMethods.GetGrpAddressSel($find("rgRepLocation").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("rep_loc_id"), rgAddress.get_sortExpressions().toString(), rgAddress.get_filterExpressions().toList(), GetAddSuccess, GetAddFailure);
                    }, 1000);

                }

                function GetAddSuccess(result) {
                    if ($find("rgRepLocation").get_masterTableView().get_selectedItems().length != 0 && $find("rgRepLocation").get_masterTableView().get_dataItems().length != 0) {

                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "tblSetupGroup"
                        }
                        var rgAddress = $find("<%= rgAddress.ClientID %>").get_masterTableView();
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgAddress.set_virtualItemCount(result[0].RowCount);
                            rgAddress.set_dataSource(result);
                            rgAddress.dataBind();
                            if (document.getElementById("<%=hfAddrSelectID.ClientID %>").value == "") {
                                rgAddress.selectItem(rgAddress.get_dataItems()[0].get_element());
                            }
                            rgAddress_GridCreated($find("<%= rgAddress.ClientID %>"), '');
                            if (currentUpdatedControl == "") {
                                $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblSetupGroup.ClientID %>");
                            }
                            else
                                $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                            currentUpdatedControl = "";
                        }
                        else if (result[0].ErrMsg == "NORECORD") {
                            BindEmptyAddressGrid()
                            $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                            currentUpdatedControl = "";
                        }
                        else {
                            $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                            currentUpdatedControl = "";
                            alert(result[0].ErrMsg);
                        }
                        if (document.getElementById("<%= hfRepLocMode.ClientID %>").value == "EDIT") {
                            showRepLocationWindow();
                        }
                    }
                }

                function GetAddFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());

                }

                function clearAddressFilter() {
                    var rgAddress = $find("<%= rgAddress.ClientID %>");
                    var filterRow = $telerik.$(rgAddress.get_element()).find(".rgFilterRow");
                    var AddType = $telerik.findElement(filterRow[0], "addTypeCode");
                    var Address1 = $telerik.findElement(filterRow[0], "address_1");
                    var Address2 = $telerik.findElement(filterRow[0], "address_2");
                    var city = $telerik.findElement(filterRow[0], "city");
                    var state = $telerik.findElement(filterRow[0], "state");
                    var zip = $telerik.findElement(filterRow[0], "zip");
                    var Effdate = $telerik.findControl(filterRow[0], "effectivaDate");
                    var active = $telerik.findControl(filterRow[0], "rcbActiveFlg");
                    var termdate = $telerik.findControl(filterRow[0], "terminationDate");

                    rgAddress.get_masterTableView().get_filterExpressions().clear();

                    if ((AddType.value != "") || (Address1.value != "") || (Address2.value != "") || (city.value != "") || (state.value != "") || (zip.value != "") ||
                        (Effdate.get_selectedDate() != "") || (active.get_value() != "All") || (termdate.get_selectedDate() != "")) {
                        if ($find("rgRepLocation").get_masterTableView().get_dataItems().length == 0) {
                            BindEmptyAddressGrid();
                        } else {

                            BindAddressGrid();
                        }
                    }
                    AddType.value = "";
                    Address1.value = "";
                    Address2.value = "";
                    city.value = "";
                    state.value = "";
                    zip.value = "";
                    Effdate.set_selectedDate("");
                    termdate.set_selectedDate("");

                    if (active.get_value() != "All")
                        active.findItemByText("All").select();

                    return false;
                }


                function rgAddress_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var editedIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        AddressType = "UPDATE";
                        document.getElementById("<%= hfAddID.ClientID%>").value = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addID");
                        document.getElementById("<%=hfAddTypID.ClientID %>").value = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["addTypID"];
                        var AddTypeCode = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["addTypeCode"];
                        var Add1 = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["address_1"];
                        var Add2 = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["address_2"];
                        var City = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["city"];
                        var State = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["state"];
                        var Zip = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["zip"];
                        var EffDt = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["effectivaDate"];
                        var Active = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["activeFlag"];
                        var TermDt = $find("rgAddress").get_masterTableView().get_dataItems()[editedIndex].get_dataItem()["terminationDate"];
                        var Effectivedate = new Date(EffDt);
                        var TerminationDate = new Date(TermDt);


                        $find("<%=rcbAddTypeCode.ClientID %>").set_text(AddTypeCode);
                        if (Add1 != null) {
                            $find("<%=rtbAddress1.ClientID %>").set_value(Add1);
                        }
                        else {
                            $find("<%=rtbAddress1.ClientID %>").set_value("");
                        }

                        $find("<%=rtbAddress2.ClientID %>").set_value(Add2);
                        $find("<%=rtbCity.ClientID %>").set_value(City);
                        $find("<%=rtbState.ClientID %>").set_value(State);
                        $find("<%=rtbZip.ClientID %>").set_value(Zip);
                        $find("<%= rdpAdrEffDate.ClientID %>").set_selectedDate(Effectivedate);
                        document.getElementById("<%=cbActiveFlag.ClientID %>").checked = Active;
                        if (TermDt != null) {
                            $find("<%= rdpAdrTermDate.ClientID %>").set_selectedDate(TerminationDate);
                        }
                        else {
                            $find("<%= rdpAdrTermDate.ClientID %>").set_selectedDate(null);
                        }

                        $find("<%= rwAddress.ClientID %>").set_title("Edit Address- " + AddTypeCode);
                        $find("<%= rwAddress.ClientID %>").show();
                        $find("<%=rcbAddTypeCode.ClientID %>").get_inputDomElement().focus();
                        args.set_cancel(true);
                    }

                    if (args.get_commandName() == "Delete") {
                        if (confirm("Are you sure you want to delete the Address Type -" + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addTypeCode") + "?")) {
                            PageMethods.AddressInsUpdDel("DELETE", sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("addID"), "", "", "", "", "", "", "", "", "", "", AddressSaveSuccess, AddressSaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpAddress.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        BindAddressGrid();
                    }
                }

                function rgAddress_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfAddrSelectID.ClientID %>").value == args.get_item().get_dataItem().addID.toString()) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function lnkAddBtn_OnClientClick(sender) {
                    if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Location or save if this is a new Location");
                        return false;
                    }
                    else {
                        AddressType = "INSERT";
                        document.getElementById("<%= hfAddID.ClientID%>").value = "";
                        document.getElementById("<%=hfAddTypID.ClientID %>").value = "";
                        $find("<%=rcbAddTypeCode.ClientID %>").clearSelection();
                        $find("<%=rtbAddress1.ClientID %>").clear();
                        $find("<%=rtbAddress2.ClientID %>").clear();
                        $find("<%=rtbCity.ClientID %>").clear();
                        $find("<%=rtbState.ClientID %>").clear();
                        $find("<%=rtbZip.ClientID %>").clear();
                        $find("<%=rdpAdrEffDate.ClientID %>").clear();
                        $find("<%=rdpAdrTermDate.ClientID %>").clear();
                        document.getElementById("<%=cbActiveFlag.ClientID %>").checked = true;
                        $find("<%= rwAddress.ClientID %>").set_title("Add Address");
                        $find("<%= rwAddress.ClientID %>").show();
                        $find("<%= rcbAddTypeCode.ClientID %>").get_inputDomElement().focus();
                        return false;
                    }
                }

                function lnkAddClearFilter_OnClientClick(sender) {
                    clearAddressFilter();
                    return false;
                }

                function lnkAddShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgRepLocation.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Reporting Location");
                        }
                        else {
                            $find('<%=rgAddress.ClientID %>').get_masterTableView().showFilterItem();
                            sender.innerHTML = "Hide Filter";
                            lnkAddFilter = "N";
                            $telerik.findElement($find("<%= rgAddress.ClientID %>").get_element(), "lnkAddClearFilter").style.display = "";
                        }
                        return false;
                    }
                    else {
                        $find('<%=rgAddress.ClientID %>').get_masterTableView().hideFilterItem();
                        sender.innerHTML = "Show Filter";
                        lnkAddFilter = "N";
                        $telerik.findElement($find("<%= rgAddress.ClientID %>").get_element(), "lnkAddClearFilter").style.display = "none";
                        clearAddressFilter();
                        return false;
                    }
                    return false;
                }


                function imgAddressRefresh_OnClientClick(sender) {
                    currentUpdatedControl = "<%= tblGrpAddress.ClientID %>";
                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    if ($find("rgRepLocation").get_masterTableView().get_dataItems().length == 0) {
                        BindEmptyAddressGrid();
                    } else {

                        BindAddressGrid();
                    }
                    return false;
                }

                function rcbAddTypeCode_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfAddTypID.ClientID %>").value = sender.get_selectedItem().get_value();
                    }
                }


                function rbAddrSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgAddress")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblGrpAddress.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        var AddressTermDate = "";
                        if (($find("<%=rdpAdrTermDate.ClientID %>").get_selectedDate() != null) && ($find("<%=rdpAdrTermDate.ClientID %>").get_selectedDate() != "")) {
                            AddressTermDate = $find("<%=rdpAdrTermDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy");
                        }
                        var activeFlag = (document.getElementById("<%=cbActiveFlag.ClientID %>").checked == true) ? "Y" : "N";
                        PageMethods.AddressInsUpdDel(AddressType, document.getElementById("<%= hfAddID.ClientID%>").value, document.getElementById("<%=hfAddTypID.ClientID %>").value, $find("<%=rtbAddress1.ClientID %>").get_value(), $find("<%=rtbAddress2.ClientID %>").get_value(), $find("<%=rtbCity.ClientID %>").get_value(), $find("<%=rtbState.ClientID %>").get_value(), $find("<%=rtbZip.ClientID %>").get_value(), $find("<%=rdpAdrEffDate.ClientID %>").get_selectedDate().format("dd-MMM-yyyy"), AddressTermDate, activeFlag, $find("rgRepLocation").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("rep_loc_id"), AddressSaveSuccess, AddressSaveFailure);
                    }
                }

                function AddressSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwAddress.ClientID %>").close();
                        document.getElementById("<%=hfAddrSelectID.ClientID %>").value = result.split("|")[1];
                        BindAddressGrid();
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[0]);
                    }
                }

                function AddressSaveFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                }


                function rbAddrCancel_OnClientClicked(sender, args) {
                    $find("<%= rwAddress.ClientID %>").close();

                }

                //--------------------------------------------------------------Contacts Grid starts-----------------------------------------------------------------------------//

                function BindEmptyGrpContactGrid() {
                    var rgContacts = $find("<%= rgContacts.ClientID %>").get_masterTableView();
                    rgContacts.set_virtualItemCount(0);
                    rgContacts.set_dataSource(new Array());
                    rgContacts.dataBind();
                //                var scrollArea = $find("<%= rgContacts.ClientID %>").GridDataDiv;
                    //                scrollArea.style.height = "30px"
                    BindEmptyGrpContactInfoGrid();
                }

                function BindEmptyGrpContactInfoGrid() {
                    var rgContactsInfo = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView();
                    rgContactsInfo.set_virtualItemCount(0);
                    rgContactsInfo.set_dataSource(new Array());
                    rgContactsInfo.dataBind();
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindGrpContactGrid() {
                    var rgContacts = $find("<%= rgContacts.ClientID %>").get_masterTableView();
                    setTimeout(function () {
                        var replocid = $find("rgRepLocation").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("rep_loc_id");
                        PageMethods.GetGrpContacts(replocid, rgContacts.get_sortExpressions().toString(), rgContacts.get_filterExpressions().toList(), GetContactListSuccess, GetContactListFailure);
                    }, 1000);

                }

                function BindGrpContactInfoGrid() {
                    var ConID = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ConID");
                    var rgContactsInfo = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView();
                    setTimeout(function () {
                        PageMethods.GetGrpContactInfo(ConID, rgContactsInfo.get_sortExpressions().toString(), rgContactsInfo.get_filterExpressions().toList(), GetContactInfoListSuccess, GetContactInfoListFailure);
                    }, 1000);
                }

                function GetContactListSuccess(result) {
                    if ($find("rgRepLocation").get_masterTableView().get_selectedItems().length != 0 && $find("rgRepLocation").get_masterTableView().get_dataItems().length != 0) {

                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "tblSetupGroup"
                        }
                        var rgContacts = $find("<%= rgContacts.ClientID %>").get_masterTableView();
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgContacts.set_virtualItemCount(result[0].RowCount);
                            rgContacts.set_dataSource(result);
                            rgContacts.dataBind();
                            if (document.getElementById("<%= hfGrpConSelectId.ClientID %>").value == "") {
                                rgContacts.selectItem(rgContacts.get_dataItems()[0].get_element());
                            }
                            rgContacts_GridCreated($find("<%= rgContacts.ClientID %>"), '');
                        }
                        else if (result[0].ErrMsg == "NORECORD") {
                            rgContacts.clearSelectedItems();
                            BindEmptyGrpContactGrid();
                            BindEmptyGrpContactInfoGrid();
                            if (document.getElementById("<%= hfRepLocMode.ClientID %>").value == "EDIT") {
                                showRepLocationWindow();
                            }
                        }
                        else {
                            $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                            currentUpdatedControl = "";
                            alert(result[0].ErrMsg);
                        }
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                    }
                }

                function GetContactListFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }


                function GetContactInfoListSuccess(result) {
                    if ($find("rgContacts").get_masterTableView().get_selectedItems().length != 0 && $find("rgContacts").get_masterTableView().get_dataItems().length != 0) {

                        var rgContactsInfo = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView();
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgContactsInfo.set_virtualItemCount(result[0].RowCount);
                            rgContactsInfo.set_dataSource(result);
                            rgContactsInfo.dataBind();
                            rgContactsInfo.selectItem(rgContactsInfo.get_dataItems()[0].get_element());
                            rgContactsInfo_GridCreated($find("<%= rgContactsInfo.ClientID %>"), '');
                        }
                        else if (result[0].ErrMsg == "NORECORD") {
                            rgContactsInfo.clearSelectedItems();
                            BindEmptyGrpContactInfoGrid();
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";

                        if (document.getElementById("<%= hfRepLocMode.ClientID %>").value == "EDIT") {
                            showRepLocationWindow();
                        }
                    }
                }

                function GetContactInfoListFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());

                }

                function rgContacts_OnCommand(sender, args) {
                    args.set_cancel(true);
                    var ConEditIndex = args.get_commandArgument();
                    if (args.get_commandName() == "Edit") {
                        conMode = "UPDATE";
                        var ConTypCode = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["ConTypCode"];
                        var FIDSSN = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["FIDSSN"];
                        var Name = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["Name"];
                        var effective_date = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["Effective_Date"];
                        var termination_date = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["Termination_date"];
                        var PortFlag = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["ShowPortFlg"];

                        var EffDate = new Date(effective_date);
                        var TermDate = new Date(termination_date);
                        document.getElementById("<% =cbConPortFlg.ClientID %>").checked = $find("rgContacts").get_masterTableView().get_dataItems()[ConEditIndex].get_dataItem()["ShowPortFlg"];
                        $find("<%= rcbContactTypes.ClientID %>").set_visible(false);
                        $find("<%= rcbContactTypes.ClientID %>").set_text(ConTypCode);
                        $find("<%= rtbSSN.ClientID%>").disable();
                        document.getElementById("<%= tdConItem.ClientID %>").style.display = 'none';
                        document.getElementById("<%= imgbtnFindParty.ClientID %>").style.display = 'none';

                        $find("<%= rtbSSN.ClientID %>").set_value(FIDSSN);
                        $find("<%= rtbSelName.ClientID %>").set_value(Name);
                        document.getElementById("<%= lblConTypItem.ClientID %>").style.display = '';
                        document.getElementById("<%= lblConTypItem.ClientID %>").innerHTML = ConTypCode
                        $find("<%= rdpConEffDate.ClientID %>").set_selectedDate(EffDate);

                        if (termination_date != null) {
                            $find("<%= rdpConTermDate.ClientID %>").set_selectedDate(TermDate);
                        }
                        else {
                            $find("<%= rdpConTermDate.ClientID %>").set_selectedDate(null);
                        }
                        $find("<%= rwContacts.ClientID %>").set_title("Edit Contact: " + ConTypCode);
                        var selectedItemIndex = $find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems()[0].get_itemIndex();
                        if (selectedItemIndex != ConEditIndex) {
                            $find("<%= rgContacts.ClientID %>").get_masterTableView().clearSelectedItems();
                            $find("<%= rgContacts.ClientID %>").get_masterTableView().get_dataItems()[ConEditIndex].set_selected(true);
                        }
                        else {
                            $find("<%= rwContacts.ClientID %>").show();
                            $find("<%= rtbSSN.ClientID %>").focus();
                        }
                    }
                    else if (args.get_commandName() == "Delete") {
                        var ConTypCode = $find("rgContacts").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["ConTypCode"];
                        if (confirm("Are you sure you want to delete this Contact -" + ConTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            conMode = "DELETE";
                            var ConID = $find("rgContacts").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ConID");
                            PageMethods.insert_update_delete_plan_contacts("", "", "", ConID, "", "", conMode, "", ConSaveSuccess, ConSaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindGrpContactGrid();
                        }
                        else {
                            BindEmptyGrpContactGrid();
                        }
                    }
                }

                function lnkContClearFilter_OnClientClick(sender) {
                    clearContactFilter();
                    return false;
                }

                function lnkConShowFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgRepLocation.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Reporting Location");
                        }
                        else {
                            $find('<%=rgContacts.ClientID %>').get_masterTableView().showFilterItem();
                            lnkConFilter = "N";
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContClearFilter").style.display = "";
                        }
                        return false;
                    }
                    else {
                        $find('<%=rgContacts.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkConFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgContacts.ClientID %>").get_element(), "lnkContClearFilter").style.display = "none";
                        clearContactFilter();
                    }
                    return false;

                }

                function imgConRefresh_OnClientClick(sender) {
                    currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                        BindGrpContactGrid();
                    }
                    else {
                        BindEmptyGrpContactGrid();
                    }
                    return false;
                }

                function rgContacts_GridCreated(sender, args) {
                    var decideHt = (browserWinHeight - tabGridHt) * 0.15;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        if (80 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "80px";
                        }
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgContactsInfo_GridCreated(sender, args) {
                    var decideHt = (browserWinHeight - tabGridHt) * 0.15;
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (decideHt > dataHeight) {
                        if (80 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                        }
                        else {
                            scrollArea.style.height = "80px";
                        }
                    }
                    else {
                        scrollArea.style.height = decideHt + "px";
                    }
                    if ($find("<%= rgContactsInfo.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        scrollArea.scrollTop = $find("<%= rgContactsInfo.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                    }
                }

                function rgContacts_OnRowSelected(sender, args) {
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    BindGrpContactInfoGrid();
                    rgRepLocation_GridCreated($find("<%= rgContactsInfo.ClientID %>"), '');

                }

                function clearContactFilter() {
                    var rgContacts = $find("<%= rgContacts.ClientID %>");
                    var filterRow = $telerik.$(rgContacts.get_element()).find(".rgFilterRow");
                    var ConTypCode = $telerik.findElement(filterRow[0], "ConTypCode");
                    var Name = $telerik.findElement(filterRow[0], "Name");
                    var FIDSSN = $telerik.findElement(filterRow[0], "FIDSSN");
                    var Effdate = $telerik.findControl(filterRow[0], "effective_date");
                    var Portal = $telerik.findControl(filterRow[0], "rcbPortFlg");
                    var termdate = $telerik.findControl(filterRow[0], "termination_date");

                    rgContacts.get_masterTableView().get_filterExpressions().clear();

                    if ((ConTypCode.value != "") || (Name.value != "") || (FIDSSN.value != "") || (Effdate.get_selectedDate() != "") || (Portal.get_value() != "All") || (termdate.get_selectedDate() != "")) {
                        if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindGrpContactGrid();
                        }
                        else {
                            BindEmptyGrpContactGrid();
                        }
                    }
                    ConTypCode.value = "";
                    Name.value = "";
                    FIDSSN.value = "";
                    Effdate.set_selectedDate("");
                    termdate.set_selectedDate("");

                    if (Portal.get_value() != "All")
                        Portal.findItemByText("All").select();

                    return false;

                }

                function rgContacts_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpConSelectId.ClientID %>").value == args.get_item().get_dataItem().ConID.toString()) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function rgContactsInfo_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "InitInsert") {
                        args.set_cancel(true);
                        if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems().length == 0) {
                            alert("Please select Contact");
                            return false;
                        }
                        else {
                            $find("<%= rcbConMethod.ClientID %>").clearSelection();
                            $find("<%= rcbConMethod.ClientID %>").get_items().clear();
                            $find("<%= rcbConMethod.ClientID %>").set_text("");
                            document.getElementById("<%= lblDtlConInfo.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConEffDate.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConTermDate.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConQlfer.ClientID %>").innerHTML = "";
                            document.getElementById("<%= lblDtlConNotes.ClientID %>").innerHTML = "";
                            $find("<%= rwContactInfo.ClientID %>").show();
                            $find("<%= rcbConMethod.ClientID %>").get_inputDomElement().focus();
                        }
                    }
                    else if (args.get_commandName() == "Delete") {
                        var InfoTypCode = $find("rgContactsInfo").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["InfoTypCode"];
                        var ConConID = $find("rgContactsInfo").get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("ConConID");
                        if (confirm("Are you sure you want to delete this Contact Info -" + InfoTypCode + "?") == true) {
                            currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            PageMethods.insert_update_delete_plan_contact_info("", "", ConConID, "DELETE", ContactInfoSaveSuccess, ContactInfoSaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort") {
                        currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgContacts.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindGrpContactInfoGrid();
                        }
                        else {
                            BindEmptyGrpContactInfoGrid();
                        }
                    }

                }

                function rgContactsInfo_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfRepLocConInofSelectId.ClientID %>").value == args.get_item().get_dataItem().ConConID.toString()) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function imgAddRecordCon_OnClientClick(sender) {
                    if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Location or save if this is a new Location");
                        return false;
                    }
                    else {
                        document.getElementById("<%= tdConItem.ClientID %>").style.display = '';
                        document.getElementById("<%= imgbtnFindParty.ClientID %>").style.display = '';
                        $find("<%= rcbContactTypes.ClientID %>").set_visible(true);
                        $find("<%= rcbContactTypes.ClientID %>").clearSelection();
                        $find("<%=rtbSSN.ClientID %>").enable();
                        document.getElementById("<%= lblConTypItem.ClientID %>").style.display = 'none';
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpConEffDate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });   // Added by Santhi on 11-01-2016                    
                        $find("<%= rdpConTermDate.ClientID %>").set_selectedDate("");
                        $find("<%= rtbSSN.ClientID %>").set_value("");
                        $find("<%= rtbSelName.ClientID %>").set_value("");
                        document.getElementById("<%= cbConPortFlg.ClientID %>").checked = false;
                        conMode = "INSERT";
                        document.getElementById("<%=hfContactPtyID.ClientID %>").value = '';
                        $find("<%= rwContacts.ClientID %>").set_title("Add Contact");
                        $find("<%= rwContacts.ClientID %>").show();
                        $find("<%= rcbContactTypes.ClientID %>").get_inputDomElement().focus();
                    }
                    return false;
                }

                function imgbtnFindParty_OnClientClick(sender) {
                    ucPartySearch();
                    return false;
                }


                function ucPartySearchReturn(selPtyID) {
                    document.getElementById("<%=hfContactPtyID.ClientID %>").value = selPtyID;
                    wsBackStage.GetPartyInfo(selPtyID, GetPartyInfoSuccess, GetParytFailure);
                }

                function GetPartyInfoSuccess(partyInfo) {
                    if (partyInfo != "Error") {
                        $find("<%= rtbSSN.ClientID %>").set_value(partyInfo.split("|")[0]);
                        $find("<%= rtbSelName.ClientID %>").set_value(partyInfo.split("|")[3] + ", " + partyInfo.split("|")[1] + " " + partyInfo.split("|")[2]);
                    }
                    else {
                        alert(partyInfo);
                    }
                }

                function GetParytFailure(result) {
                    alert(result.get_message());
                }

                function rbConSave_OnClientClicked(sender, args) {
                    var ConID = "";
                    var con_pty_id = "";
                    var con_typ_id = "";
                    var replocid = "";

                    if (!Page_ClientValidate("vgContacts")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        if (currentUpdatedControl != "") {
                            currentUpdatedControl = "<%= tblGrpContacts.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        if (conMode == "INSERT") {
                            con_pty_id = document.getElementById("<%=hfContactPtyID.ClientID %>").value
                            con_typ_id = $find("<%= rcbContactTypes.ClientID %>").get_value();
                            replocid = $find("rgRepLocation").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("rep_loc_id");
                        }
                        else {
                            ConID = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ConID");
                        }
                        var portflag = (document.getElementById("<%=cbConPortFlg.ClientID %>").checked == true) ? "Y" : "N";
                        var ConEffDate = $find("<%= rdpConEffDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                        var ConTermDate = "";
                        if ($find("<%= rdpConTermDate.ClientID %>").get_selectedDate() != null)
                            ConTermDate = $find("<%= rdpConTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");

                        PageMethods.insert_update_delete_plan_contacts(replocid, con_pty_id, con_typ_id, ConID, ConEffDate, ConTermDate, conMode, portflag, ConSaveSuccess, ConSaveFailure);
                    }
                    return false;

                }


                function ConSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwContacts.ClientID %>").close();
                        conMode = "";
                        document.getElementById("<%= hfGrpConSelectId.ClientID %>").value = result.split("|")[1];
                        BindGrpContactGrid();
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        conMode = "";
                        return false;
                    }
                }

                function ConSaveFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    conMode = "";
                    return false;
                }

                function rbConCancel_OnClientClicked(sender, args) {
                    $find("<%= rwContacts.ClientID %>").close();
                    conMode = "";

                }

                function rcbConMethod_OnClientItemsRequesting(sender, args) {
                    args.get_context()["Contact_ptyId"] = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ContactPtyID");

                }

                function rcbConMethod_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%= lblDtlConInfo.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("info");
                        document.getElementById("<%= lblDtlConEffDate.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("effective_date");
                        document.getElementById("<%= lblDtlConTermDate.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("termination_date");
                        document.getElementById("<%= lblDtlConQlfer.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("qualifier");
                        document.getElementById("<%= lblDtlConNotes.ClientID %>").innerHTML = sender.get_selectedItem().get_attributes().getAttribute("notes");
                    }
                }

                function rbConInfoSave_OnClientClicked(sender, args) {
                    if (!Page_ClientValidate("vgContactInfo")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblConInfo.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        var ConID = $find("rgContacts").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("ConID");
                        var ConInfoId = $find("<%= rcbConMethod.ClientID %>").get_value();
                        PageMethods.insert_update_delete_plan_contact_info(ConID, ConInfoId, "", "INSERT", ContactInfoSaveSuccess, ContactInfoSaveFailure);
                    }
                    return false;
                }

                function ContactInfoSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwContactInfo.ClientID %>").close();
                        document.getElementById("<%= hfRepLocConInofSelectId.ClientID %>").value = result.split("|")[1];
                        BindGrpContactInfoGrid();
                        return false;
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        return false;
                    }
                }

                function ContactInfoSaveFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }

                function rbConInfoCancel_OnClientClicked(sender, args) {
                    $find("<%= rwContactInfo.ClientID %>").close();

                }


                //----------------------------------------------------------Customer service Grid starts-------------------------------------------------------------------------------//

                function BindEmptyGrpCustServiceGrid() {
                    var rgCustomerService = $find("<%= rgCustomerService.ClientID %>").get_masterTableView();
                    rgCustomerService.set_dataSource(new Array());
                    rgCustomerService.dataBind();
                //                var scrollArea = $find("<%= rgCustomerService.ClientID %>").GridDataDiv;
                    //                scrollArea.style.height = "30px"
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindGrpCustServiceGrid(GrpId) {
                    var GrpId = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                    var rgCustomerService = $find("<%= rgCustomerService.ClientID %>").get_masterTableView();
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= rpvCustomerService.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    PageMethods.GetGrpCustService(GrpId, rgCustomerService.get_sortExpressions().toString(), rgCustomerService.get_filterExpressions().toList(), GetGrpCustServiceSuccess, GetGrpCustServiceFailure);
                }


                function GetGrpCustServiceSuccess(result) {
                    var rgCustomerService = $find("<%= rgCustomerService.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgCustomerService.set_virtualItemCount(result[0].RowCount);
                        rgCustomerService.set_dataSource(result);
                        rgCustomerService.dataBind();
                        rgCustomerService.selectItem(rgCustomerService.get_dataItems()[0].get_element());
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyGrpCustServiceGrid();
                        rgCustomerService.clearSelectedItems();
                    }
                    else if (result[0].ErrMsg == "Session Expired") {
                        alert("Session Expired");
                    }
                    else {
                        alert(result[0].ErrMsg);
                    }
                    rgCustomerService_OnGridCreated($find("<%= rgCustomerService.ClientID %>"), '');
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function GetGrpCustServiceFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function rgCustomerService_OnGridCreated(sender, args) {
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
                    var otherControlsHeight = 475;

                    if (browserWinHeight - otherControlsHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        if (browserWinHeight - otherControlsHeight <= 100)
                            scrollArea.style.height = 100 + "px";
                        else
                            scrollArea.style.height = browserWinHeight - otherControlsHeight + "px";
                    }

                    if ($find("<%= rgCustomerService.ClientID %>") != null) {
                        if ($find("<%= rgCustomerService.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgCustomerService.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function rgCustomerService_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Filter")) {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpCustomerService.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value != "") {
                            BindGrpCustServiceGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                        }
                        else {
                            BindEmptyGrpCustServiceGrid();
                        }
                    }
                }

                function rgCustomerService_OnRowDataBound(sender, args) {
                    var lnkCSComment = args.get_item().findElement("lnkCSComment");
                    var lblCSComment = args.get_item().findElement("lblCSComment");

                    if (args.get_item().get_dataItem().cs_rep_comment != null) {
                        if (args.get_item().get_dataItem().cs_rep_comment.length > 20) {
                            if (lnkCSComment != null) {
                                args.get_item().findElement("lnkCSComment").innerHTML = args.get_dataItem()["cs_rep_comment"];
                                args.get_item().findElement("lblCSComment").style.display = "none"
                                lnkCSComment.setAttribute("RowIndex", args.get_item().get_itemIndexHierarchical());
                                args.get_item().findElement("lnkCSComment").style.display = ""
                            }
                        }
                        else if (args.get_item().get_dataItem().cs_rep_comment.length < 20) {
                            if (lblCSComment != null) {
                                args.get_item().findElement("lblCSComment").innerHTML = args.get_dataItem()["cs_rep_comment"];
                                args.get_item().findElement("lnkCSComment").style.display = "none"
                                args.get_item().findElement("lblCSComment").style.display = ""
                            }
                        }
                    }
                    else {
                        args.get_item().findElement("lblCSComment").innerHTML = "";
                        args.get_item().findElement("lnkCSComment").innerHTML = "";
                    }
                }

                function lnkGrpCustmClearFilter_OnClientClick(sender) {
                    ClearCustomerServiceFilter();
                    return false;
                }

                function imgCustRefresh_OnClientClick(sender) {
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= rpvCustomerService.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value != "") {
                        BindGrpCustServiceGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                    }
                    else {
                        BindEmptyGrpCustServiceGrid();
                    }
                    return false;
                }

                function lnkGrpCustmFilt_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == "") {
                            alert("Please select Group");
                        }
                        else {
                            $find('<%=rgCustomerService.ClientID %>').get_masterTableView().showFilterItem();
                            lnkCustServFilter = "N";
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkGrpCustmClearFilter").style.display = "";
                        }
                        return false;
                    }
                    else {
                        $find('<%=rgCustomerService.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkCustServFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgCustomerService.ClientID %>").get_element(), "lnkGrpCustmClearFilter").style.display = "none";
                        ClearCustomerServiceFilter();
                    }
                    return false;
                }

                function ClearCustomerServiceFilter() {
                    var rgCustomerService = $find("<%= rgCustomerService.ClientID %>");
                    var filterRow = $telerik.$(rgCustomerService.get_element()).find(".rgFilterRow");
                    var cst_call_typ_code = $telerik.findElement(filterRow[0], "cst_call_typ_code");
                    var called_by = $telerik.findElement(filterRow[0], "called_by");
                    var contact_info = $telerik.findElement(filterRow[0], "contact_info");
                    var cs_rep_comment = $telerik.findElement(filterRow[0], "cs_rep_comment");
                    var call_time = $telerik.findControl(filterRow[0], "call_time");
                    var cst_source = $telerik.findElement(filterRow[0], "cst_source");
                    var cst_status = $telerik.findElement(filterRow[0], "cst_status");
                    var cs_username = $telerik.findElement(filterRow[0], "cs_username");
                    var resolved_username = $telerik.findElement(filterRow[0], "resolved_username");
                    var resolved_date = $telerik.findControl(filterRow[0], "resolved_date");
                    var resolver_comment = $telerik.findElement(filterRow[0], "resolver_comment");

                    rgCustomerService.get_masterTableView().get_filterExpressions().clear();

                    if ((cst_call_typ_code.value != "") || (called_by.value != "") || (contact_info.value != "") || (cs_rep_comment.value != "") || (call_time.get_selectedDate() != null) || (cst_source.value != "") || (cst_status.value != "") || (cs_username.value != "") || (resolved_username.value != "") || (resolved_date.get_selectedDate() != null) || (resolver_comment.value != "")) {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value != "") {
                            BindGrpCustServiceGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                        }
                        else {
                            BindEmptyGrpCustServiceGrid();
                        }
                    }

                    cst_call_typ_code.value = "";
                    called_by.value = "";
                    contact_info.value = "";
                    cs_rep_comment.value = "";
                    call_time.set_selectedDate("");
                    cst_source.value = "";
                    cst_status.value = "";
                    cs_username.value = "";
                    resolved_username.value = "";
                    resolved_date.set_selectedDate("");
                    resolver_comment.value = "";
                }

                function lnkGrpCSComment_OnClientClick(sender) {
                    var rgCustomerService = $find("<%= rgCustomerService.ClientID %>");
                    rgCustomerService.get_masterTableView().clearSelectedItems();
                    rgCustomerService.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].set_selected(true);
                    var Comment = rgCustomerService.get_masterTableView().get_dataItems()[sender.getAttribute("RowIndex")].get_dataItem()["cs_rep_comment"];
                    $find("<%= rtbCSComment.ClientID %>").set_value(Comment);
                    $find("<%=rwCSComment.ClientID %>").show();
                    return false;

                }

                //-----------------------------------------------------------Provided Service Grid Starts----------------------------------------------------------------------//

                var ProvidServClear = "Y";

                function ClearBatchEditingChanges(sender) {
                    $find("<%= rlbProvServices.ClientID %>").get_items().clear();
                    sender.get_batchEditingManager()._changes = {};
                    $('#' + sender.get_id() + ' td.rgBatchChanged').removeClass('rgBatchChanged')
                    sender.repaint();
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
                function BindEmptyProvServGrid() {
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>").get_masterTableView();
                    rgGrpProvService.set_virtualItemCount(0);
                    rgGrpProvService.set_dataSource(new Array());
                    rgGrpProvService.dataBind();
                    var scrollArea = $find("<%= rgGrpProvService.ClientID %>").GridDataDiv;
                    scrollArea.style.height = "30px"
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindProvServGrid() {
                    var GrpId = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>").get_masterTableView();
                    var ProvServiceGridHasChanges = $find("<%= rgGrpProvService.ClientID %>").get_batchEditingManager().hasChanges($find("<%= rgGrpProvService.ClientID %>").get_masterTableView());
                    if (ProvServiceGridHasChanges == true)
                        ClearBatchEditingChanges($find("<%= rgGrpProvService.ClientID %>"));
                    DeleteNegativeIndexItem($find("<%= rgGrpProvService.ClientID %>"));
                    PageMethods.GetGrpProvidedService(GrpId, rgGrpProvService.get_sortExpressions().toString(), rgGrpProvService.get_filterExpressions().toList(), GetGrpProvServiceSuccess, GetGrpProvServiceFailure);

                }

                function GetGrpProvServiceSuccess(result) {
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgGrpProvService.set_virtualItemCount(result[0].RowCount);
                        rgGrpProvService.set_dataSource(result);
                        rgGrpProvService.dataBind();
                        rgGrpProvService.selectItem(rgGrpProvService.get_dataItems()[0].get_element());
                        rgGrpProvService_OnGridCreated($find("<%= rgGrpProvService.ClientID %>"), '');
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmptyProvServGrid();
                        rgGrpProvService.clearSelectedItems();
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result[0].ErrMsg);
                    }
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function GetGrpProvServiceFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());

                }

                function lnkAddProvServ_OnClientClick(sender, args) {
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>");
                    ProvidServClear = "N";

                    if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == "") {
                        alert("Please select a group or save if this is a new group");
                        return false;
                    }
                    else {
                        var lnkRptFilter = $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter");
                        if (lnkRptFilter.innerHTML == "Hide Filter") {
                            alert("Please hide filter");
                            return false;
                        }
                        rgGrpProvService.get_batchEditingManager().addNewRecord(rgGrpProvService.get_masterTableView());
                        rgGrpProvService_OnGridCreated($find("<%= rgGrpProvService.ClientID %>"), '');
                        return false;
                    }
                    return false;
                }


                function rgGrpProvService_OnGridCreated(sender, args) {
                    if (sender != null) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (150 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgGrpProvService.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgGrpProvService.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = 150 + "px";
                            $find("<%= rgGrpProvService.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgGrpProvService.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgGrpProvService.ClientID %>") != null) {
                            if ($find("<%= rgGrpProvService.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                           //scrollArea.scrollTop = $find("<%= rgGrpProvService.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }
                }

                function rgGrpProvService_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if ((args.get_commandName() == "Sort") || (args.get_commandName() == "Filter")) {
                        var ProvServGridHasChanges = $find('<%=rgGrpProvService.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgGrpProvService.ClientID %>').get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel the changes");
                            args.set_cancel(true);
                        }
                        else {
                            currentUpdatedControl = "<%= tblProvidedServices.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value != "") {
                                BindProvServGrid();
                            }
                            else {
                                BindEmptyProvServGrid();
                            }
                        }
                    }
                }

                function DeleteProvidedService(sender) {
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>");
                    var grp_adm_serv_id = sender.getAttribute("grp_adm_serv_id");
                    var adm_serv_code = sender.getAttribute("adm_serv_code");
                    if (confirm("Are you sure you want to delete the Service - " + adm_serv_code + "?")) {
                        if (rgGrpProvService.get_batchEditingManager().hasChanges(rgGrpProvService.get_masterTableView()) == false) {
                            currentUpdatedControl = "<%= tblProvidedServices.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            FormAdmServxml(grp_adm_serv_id, "", "", "", "", "DELETE");
                            AdmServXml = "<Groups>" + AdmServXml + "</Groups>";
                            PageMethods.insert_update_delete_provided_service(AdmServXml, "", grp_adm_serv_id, ProvidedServiceSaveSuccess, ProvidedServiceSaveFailure);
                        }
                        else {
                            alert("Please save or cancel the changes");
                        }
                    }
                    return false;
                }

                function rcbAdminServices_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        var rcbAdminServices = sender.get_id();
                        var rtbAdmDes = $find(rcbAdminServices.replace("adm_serv_code_Insert_rcbAdminServices", "description_Insert_rtbAdmDes"));
                        document.getElementById(rcbAdminServices.replace("adm_serv_code_Insert_rcbAdminServices", "adm_serv_id_hfAdmServID")).value = sender.get_value();
                        rtbAdmDes.set_value(sender.get_selectedItem().get_attributes().getAttribute("description"));
                    }
                }


                function rcbAdminServices_OnClientItemsRequesting(sender, args) {
                    args.get_context()["grp_id"] = document.getElementById("<%= hfSelectedGrpId.ClientId %>").value;
                }

                function rcbAdminServices_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.select();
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
                                    alert(sender.get_items().getItem(0).get_attributes().getAttribute("ErrorMsg"));
                                    return false;
                                }
                            }
                        }
                    }
                }
                function lbProvCancelChanges_OnClientClick(sender) {
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>");
                    var rgGrpProvServChanges = rgGrpProvService.get_batchEditingManager().hasChanges(rgGrpProvService.get_masterTableView());

                    if (rgGrpProvServChanges == true) {
                        if (confirm("There are unsaved changes. Are you sure you want to continue?")) {
                            BindProvServGrid();
                        }
                        else {
                            return false;
                        }
                    }
                    else {
                        BindProvServGrid();
                        return false;
                    }
                    return false;
                }

                function lnkRptFilter_OnClientClick(sender, args) {
                    if (sender.innerHTML == "Show Filter") {
                        var ProvServGridHasChanges = $find('<%=rgGrpProvService.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgGrpProvService.ClientID %>').get_masterTableView());
                        if (ProvServGridHasChanges) {
                            alert("Please save or cancel the changes");
                            return false;
                        }
                        else {
                            if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == "") {
                                alert("Please select Group");
                            }
                            else {
                                $find("<%= rgGrpProvService.ClientID %>").get_masterTableView().showFilterItem();
                                lnkProvServFilter = "N";
                                sender.innerHTML = "Hide Filter";
                                $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter").style.display = "";
                                $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkProvServClearFilter").style.display = "";
                            }
                            return false;
                        }
                    }
                    else {
                        $find("<%= rgGrpProvService.ClientID %>").get_masterTableView().hideFilterItem();
                        lnkProvServFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkRptFilter").style.display = "";
                        $telerik.findElement($find("<%= rgGrpProvService.ClientID %>").get_element(), "lnkProvServClearFilter").style.display = "none";
                        ClearProvServiceFilter();
                    }
                    return false;
                }


                function lnkProvServClearFilter_OnClientClick(sender, args) {
                    ClearProvServiceFilter();
                    return false;
                }

                function ClearProvServiceFilter() {
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>");
                    var filterRow = $telerik.$(rgGrpProvService.get_element()).find(".rgFilterRow");
                    var adm_serv_code = $telerik.findElement(filterRow[0], "adm_serv_code");
                    var description = $telerik.findElement(filterRow[0], "description");
                    var effectivaDate = $telerik.findElement(filterRow[0], "effective_date");
                    var terminationDate = $telerik.findElement(filterRow[0], "termination_date");
                    rgGrpProvService.get_masterTableView().get_filterExpressions().clear();

                    if (adm_serv_code.value != "" || description.value != "" || effectivaDate.value != "" || terminationDate.value != "") {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value != "") {
                            BindProvServGrid();
                        }
                        else {
                            BindEmptyProvServGrid();
                        }
                    }

                    adm_serv_code.value = "";
                    description.value = "";
                    effectivaDate.value = "";
                    terminationDate.value = "";
                }

                function rgGrpProvService_OnRowDataBound(sender, args) {
                    var grp_adm_serv_id = args.get_dataItem()["grp_adm_serv_id"];
                    var adm_serv_code = args.get_dataItem()["adm_serv_code"];
                    if (args.get_item().findElement("GrpProvServDelClmn") != null) {
                        document.getElementById(args.get_item().findElement("GrpProvServDelClmn").id).setAttribute("grp_adm_serv_id", grp_adm_serv_id);
                        document.getElementById(args.get_item().findElement("GrpProvServDelClmn").id).setAttribute("adm_serv_code", adm_serv_code);
                        document.getElementById(args.get_item().findElement("GrpProvServDelClmn").id).setAttribute("onclick", "javascript:return DeleteProvidedService(this)");
                    }
                }


                function rgGrpProvService_OnBatchEditOpened(sender, args) {

                    if (args.get_columnUniqueName() === "adm_serv_code") {
                        var AdminSerCell = args.get_cell();
                        var rcbAdminServices = $telerik.findControl(AdminSerCell, "rcbAdminServices")

                        if (rcbAdminServices != null) {
                            if (ProvidServClear == "N") {
                                rcbAdminServices.clearSelection();
                                ProvidServClear = "Y"
                            }
                        }
                        rgGrpProvService_OnGridCreated($find("<%= rgGrpProvService.ClientID %>"), '');
                    }
                }

                function rgGrpProvService_OnBatchEditCellValueChanged(sender, args) {
                    if (sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1].getDataKeyValue("grp_adm_serv_id") != undefined) {
                        if (args.get_columnUniqueName() == "effective_date" || args.get_columnUniqueName() == "termination_date" || args.get_columnUniqueName() == "MEMO") {
                            var dataItem = sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1];
                            var grp_adm_serv_id = dataItem.getDataKeyValue("grp_adm_serv_id");
                            var old_effective_date = new Date(dataItem.getDataKeyValue("effective_date")).format("MM-dd-yyyy");
                            var old_termination_date;
                            if (dataItem.getDataKeyValue("termination_date") != " ")
                                old_termination_date = new Date(dataItem.getDataKeyValue("termination_date")).format("MM-dd-yyyy");
                            else
                                old_termination_date = "";

                            var old_notes = dataItem.getDataKeyValue("memo");
                            if (args.get_columnUniqueName() == "effective_date") {
                                var effective_date = args.get_editorValue();
                                var termination_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "termination_date"));
                                var memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "MEMO"));
                            }
                            else if (args.get_columnUniqueName() == "termination_date") {
                                var effective_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "effective_date"));
                                var termination_date = args.get_editorValue();
                                var memo = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "MEMO"));
                            }
                            else {
                                var memo = args.get_editorValue();
                                var effective_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "effective_date"));
                                var termination_date = sender.get_batchEditingManager().getCellValue(sender.get_masterTableView().getCellByColumnUniqueName(sender.get_masterTableView().get_dataItems()[args.get_row().rowIndex - 1], "termination_date"));
                            }

                            var rlbProvServices = $find("<%= rlbProvServices.ClientID %>");
                            var adm_serv_id = dataItem.getDataKeyValue("adm_serv_id");
                            var matchItem = rlbProvServices.findItemByValue(grp_adm_serv_id);

                            if (matchItem == null) {
                                var item = new Telerik.Web.UI.RadListBoxItem();
                                item.set_text(effective_date + "|" + termination_date + "|" + memo + "|" + adm_serv_id);
                                item.set_value(grp_adm_serv_id);
                                rlbProvServices.trackChanges();
                                rlbProvServices.get_items().add(item);
                                rlbProvServices.commitChanges();
                            }
                            else {
                                if (effective_date != old_effective_date || termination_date != old_termination_date || memo != old_notes) {
                                    matchItem.set_text(effective_date + "|" + termination_date + "|" + memo + "|" + adm_serv_id);
                                }
                                else {
                                    rlbProvServices.trackChanges();
                                    rlbProvServices.get_items().remove(matchItem);
                                    rlbProvServices.commitChanges();
                                }
                            }
                        }
                    }
                }

                var AdmServXml = "";

                function ibProvServiceSaveChanges_OnClientClick(sender) {
                    AdmServXml = "";
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>");
                    var rgAltKeyChanges = rgGrpProvService.get_batchEditingManager().hasChanges(rgGrpProvService.get_masterTableView());
                    if (rgAltKeyChanges == true) {
                        currentUpdatedControl = "<%= tblProvidedServices.ClientID %>"
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        //for update items
                        var rlbProvServices = $find("<%= rlbProvServices.ClientID %>");
                        var listBoxItemCount = rlbProvServices.get_items().get_count();
                        if (listBoxItemCount > 0) {
                            for (listItemIndex = 0; listItemIndex < listBoxItemCount; listItemIndex++) {
                                var item = rlbProvServices.getItem(listItemIndex);
                                FormAdmServxml(item.get_value(), item.get_text().split("|")[3], item.get_text().split("|")[0], item.get_text().split("|")[1], item.get_text().split("|")[2], "UPDATE");
                            }
                        //                        AdmServXml = "<Groups>" + AdmServXml + "</Groups>";
                        //                        var grp_id = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems(0)[0].getDataKeyValue("grp_id");
                            //                        PageMethods.insert_update_delete_provided_service(AdmServXml, grp_id, "", "UPDATE", ProvidedServiceSaveSuccess, ProvidedServiceSaveFailure);
                            //                        return false;
                        }
                        var masterTableView = rgGrpProvService.get_masterTableView();
                        var dataItemCount = masterTableView.get_dataItems().length;
                        for (itemIndex = 0; itemIndex < dataItemCount; itemIndex++) {
                            var dataItem = masterTableView.get_dataItems()[itemIndex];
                            if (dataItem.get_itemIndexHierarchical() < 0) {
                                var GrpAdmServId, adm_serv_id, EffDate, TermDate, Notes, AdmServ_cell, Eff_cell, Term_cell, Memo_Cell;
                                AdmServ_cell = dataItem.get_cell("adm_serv_id");
                                adm_serv_id = rgGrpProvService.get_batchEditingManager().getCellValue(AdmServ_cell);
                                Eff_cell = dataItem.get_cell("effective_date");
                                EffDate = rgGrpProvService.get_batchEditingManager().getCellValue(Eff_cell);
                                Term_cell = dataItem.get_cell("termination_date");
                                TermDate = rgGrpProvService.get_batchEditingManager().getCellValue(Term_cell);
                                Memo_Cell = dataItem.get_cell("MEMO");
                                Memo = rgGrpProvService.get_batchEditingManager().getCellValue(Memo_Cell);
                                FormAdmServxml(GrpAdmServId, adm_serv_id, EffDate, TermDate, Memo, "INSERT");
                            }
                        }

                        AdmServXml = "<Groups>" + AdmServXml + "</Groups>";
                        var grp_id = $find("<%= rgGroups.ClientID %>").get_masterTableView().get_dataItems(0)[0].getDataKeyValue("grp_id");
                        PageMethods.insert_update_delete_provided_service(AdmServXml, grp_id, "", ProvidedServiceSaveSuccess, ProvidedServiceSaveFailure);
                        return false;
                    }
                    else {
                        alert("No changes to save");
                    }
                    return false;
                }

                function FormAdmServxml(GrpAdmServId, AdmServId, EffDate, TermDate, Memo, Mode) {
                    var Effective_Date = new Date(EffDate).format("dd-MMM-yy");
                    var termination_Date
                    if (TermDate != "") {
                        termination_Date = new Date(TermDate).format("dd-MMM-yy");
                    }
                    else {
                        termination_Date = "";
                    }

                    AdmServXml = AdmServXml + "<AdmServ><EffectiveDate>" + Effective_Date + "</EffectiveDate>";
                    AdmServXml = AdmServXml + "<AdmServId>" + AdmServId + "</AdmServId>";
                    AdmServXml = AdmServXml + "<TerminationDate>" + termination_Date + "</TerminationDate>";
                    AdmServXml = AdmServXml + "<GrpAdmServId>" + GrpAdmServId + "</GrpAdmServId>";
                    AdmServXml = AdmServXml + "<Memo>" + Memo + "</Memo>";
                    AdmServXml = AdmServXml + "<Mode>" + Mode + "</Mode></AdmServ>";
                }

                function ProvidedServiceSaveSuccess(result) {
                    if (result == "SUCCESS") {
                        BindProvServGrid();
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result);
                    }
                    var rlbProvServices = $find("<%= rlbProvServices.ClientID %>").get_items();
                    rlbProvServices.clear();
                }

                function ProvidedServiceSaveFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                }

                function imgProvServRefresh_OnClientClick(sender) {
                    var rgGrpProvService = $find("<%= rgGrpProvService.ClientID %>");
                    var ProvServGridHasChanges = $find('<%=rgGrpProvService.ClientID %>').get_batchEditingManager().hasChanges($find('<%=rgGrpProvService.ClientID %>').get_masterTableView());
                    if (ProvServGridHasChanges) {
                        alert("Please save or cancel the changes");
                        return false;
                    }
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblProvidedServices.ClientID %>"
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    if (rgGrpProvService.get_masterTableView().get_dataItems().length == 0) {
                        BindEmptyProvServGrid();
                    } else {
                        BindProvServGrid();
                    }

                    return false;
                }
                //-----------------------------------------------------------Provided Service Grid End----------------------------------------------------------------------//

                //-----------------------------------------------------------------Portal Links Tab Starts--------------------------------------------------------------------//

                var PortLnkType = "";
                var Editprtlnkid = "";

                function BindEmpGrpPortalLinkGrid() {
                    var rgGrpPortalLink = $find("<%= rgGrpPortalLink.ClientID %>").get_masterTableView();
                    rgGrpPortalLink.set_dataSource(new Array());
                    rgGrpPortalLink.dataBind();
                //                var scrollArea = $find("<%= rgGrpPortalLink.ClientID %>").GridDataDiv;
                    //                scrollArea.style.height = "30px"
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindGrpPortalLinkGrid(GrpId) {
                    var GrpId = document.getElementById("<%= hfSelectedGrpId.ClientID %>").value;
                    var rgGrpPortalLink = $find("<%= rgGrpPortalLink.ClientID %>").get_masterTableView();
                    PageMethods.GetGrpPortalLink(GrpId, rgGrpPortalLink.get_sortExpressions().toString(), rgGrpPortalLink.get_filterExpressions().toList(), GetGrpPortalLinkSuccess, GetGrpPortalLinkFailure);

                }

                function GetGrpPortalLinkSuccess(result) {
                    var rgGrpPortalLink = $find("<%= rgGrpPortalLink.ClientID %>").get_masterTableView();
                    if (result[0].ErrMsg == "SUCCESS") {
                        rgGrpPortalLink.set_virtualItemCount(result[0].RowCount);
                        rgGrpPortalLink.set_dataSource(result);
                        rgGrpPortalLink.dataBind();
                        if (document.getElementById("<%= hfGrpPortLnkSelectId.ClientID %>").value == "") {
                            rgGrpPortalLink.selectItem(rgGrpPortalLink.get_dataItems()[0].get_element());
                        }
                    }
                    else if (result[0].ErrMsg == "NORECORD") {
                        BindEmpGrpPortalLinkGrid();
                        rgGrpPortalLink.clearSelectedItems();
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result[0].ErrMsg);
                    }

                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function GetGrpPortalLinkFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());

                }

                function rgGrpPortalLink_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        PortLnkType = "UPDATE";
                        var website = $find("rgGrpPortalLink").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["website"];
                        var displayLinkAs = $find("rgGrpPortalLink").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["display_link_desc"];
                        Editprtlnkid = $find("rgGrpPortalLink").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["port_other_link_id"];
                        $find("<%= rtbWebsite.ClientID %>").set_value(website);
                        $find("<%= rtbDisplaylLinkAs.ClientID %>").set_value(displayLinkAs);
                        $find("<%= rtbPortLnkDescription.ClientID %>").set_value($find("rgGrpPortalLink").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["description"]);
                        $find("<%= rwPortalLinks.ClientID %>").set_title("Edit Portal Link: " + website);
                        $find("<%= rwPortalLinks.ClientID %>").show();
                        $find("<%= rtbWebsite.ClientID %>").focus();
                    }
                    else if (args.get_commandName() == "Delete") {
                        var website = $find("rgGrpPortalLink").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["website"];
                        var displayLinkAs = $find("rgGrpPortalLink").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["display_link_desc"];
                        var delportlnkid = $find("rgGrpPortalLink").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["port_other_link_id"];
                        if (confirm("Are you sure you want to delete this Portal Link -" + website + "?") == true) {
                            if (currentUpdatedControl == "") {
                                currentUpdatedControl = "<%= tblGrpPortalLinks.ClientID %>";
                                $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            }
                            PageMethods.insert_update_delete_PortalLinks("", "", "","", delportlnkid, "DELETE", PortLnkSaveSuccess, PortLnkSaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "<%= tblGrpPortalLinks.ClientID %>";
                            $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        }
                        if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value != "") {
                            BindGrpPortalLinkGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                        }
                        else {
                            BindEmpGrpPortalLinkGrid();
                        }
                    }
                }


                function rgGrpPortalLink_GridCreated(sender, args) {
                    var scrollArea = sender.GridDataDiv;
                    var dataHeight = sender.get_masterTableView().get_element().clientHeight;

                    if (150 > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        scrollArea.style.height = 75 + "px";
                    }

                }

                function rgGrpPortalLink_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpPortLnkSelectId.ClientID %>").value == args.get_item().get_dataItem().port_other_link_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }

                }

                function imgAddRecordPort_OnClientClick(sender) {
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value == "") {
                        alert("Please select a Group or save if this is a new Group");
                        return false;
                    }
                    else {
                        PortLnkType = "INSERT";
                        $find("<%= rtbWebsite.ClientID %>").set_value("");
                        $find("<%= rtbDisplaylLinkAs.ClientID %>").set_value("");
                        $find("<%= rtbPortLnkDescription.ClientID %>").set_value("");
                        $find("<%= rwPortalLinks.ClientID %>").set_title("Add Portal Link");
                        $find("<%= rwPortalLinks.ClientID %>").show();
                        $find("<%= rtbWebsite.ClientID %>").focus();
                    }
                    return false;
                }

                function lnkPortLnkFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientID %>").value == "") {
                            alert("Please select Group");
                        }
                        else {
                            $find('<%= rgGrpPortalLink.ClientID %>').get_masterTableView().showFilterItem();
                            lnkPortFilter = "N";
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgGrpPortalLink.ClientID %>").get_element(), "lnkPrtClearFilter").style.display = "";
                        }
                        return false;
                    }
                    else {
                        $find('<%= rgGrpPortalLink.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkPortFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgGrpPortalLink.ClientID %>").get_element(), "lnkPrtClearFilter").style.display = "none";
                        clearPortLinkFilter();
                    }
                    return false;
                }

                function imgPortRefresh_OnClientClick(sender) {
                    currentUpdatedControl = "<%= tblGrpPortalLinks.ClientID %>";
                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value != "") {
                        BindGrpPortalLinkGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                    }
                    else {
                        BindEmpGrpPortalLinkGrid();
                    }
                    return false;
                }

                function lnkPrtClearFilter_OnClientClick(sender) {
                    clearPortLinkFilter();
                    return false;
                }


                function clearPortLinkFilter() {
                    var rgGrpPortalLink = $find("<%= rgGrpPortalLink.ClientID %>");
                    var filterRow = $telerik.$(rgGrpPortalLink.get_element()).find(".rgFilterRow");
                    var website = $telerik.findElement(filterRow[0], "website");
                    var display_link_desc = $telerik.findElement(filterRow[0], "display_link_desc");
                    var description = $telerik.findElement(filterRow[0], "description");

                    rgGrpPortalLink.get_masterTableView().get_filterExpressions().clear();

                    if ((website.value != "") || (description.value != "") || (display_link_desc.value != "")) {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value != "") {
                            BindGrpPortalLinkGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                        }
                        else {
                            BindEmpGrpPortalLinkGrid();
                        }
                    }

                    website.value = "";
                    display_link_desc.value = "";
                    description.value = "";
                    return false;
                }

                function rbCancelGrpPortLnk_OnClientClicked(sender, args) {
                    $find("<%= rwPortalLinks.ClientID %>").close();

                }

                function rbSaveGrpPortLnk_OnClientClicked(sender, args) {
                    var Port_oth_lnk_id = "";

                    if (!Page_ClientValidate("vgportalLinks")) {
                        Page_BlockSubmit = false;
                    }
                    else {
                        currentUpdatedControl = "<%= tblGrpPortalLinks.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        if (PortLnkType == "UPDATE") {
                            Port_oth_lnk_id = Editprtlnkid;
                        }
                        var website = $find("<%= rtbWebsite.ClientID %>").get_value();
                        var display_link_desc = $find("<%= rtbDisplaylLinkAs.ClientID %>").get_value();
                        var desc = $find("<%= rtbPortLnkDescription.ClientID %>").get_value();
                        var GrpId = document.getElementById("<%= hfSelectedGrpId.ClientId %>").value;
                        PageMethods.insert_update_delete_PortalLinks(website, desc,display_link_desc, GrpId, Port_oth_lnk_id, PortLnkType, PortLnkSaveSuccess, PortLnkSaveFailure);
                    }
                    return false;
                }

                function PortLnkSaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwPortalLinks.ClientID %>").close();
                        document.getElementById("<%= hfGrpPortLnkSelectId.ClientID %>").value = result.split("|")[1];
                        BindGrpPortalLinkGrid(document.getElementById("<%= hfSelectedGrpId.ClientID %>").value);
                        return false;
                    }
                    else {
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        alert(result.split("|")[1]);
                        return false;
                    }
                }

                function PortLnkSaveFailure(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    alert(result.get_message());
                    return false;
                }

                //------------------------------------------------------------------------- Alt Keys Tab Starts ----------------------------------------------------------------------//

                var AltKeyType = "";
                var EditObjInsId = "";

                function BindEmptyGrpAltKeyGrid() {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                    rgAltKeys.set_dataSource(new Array());
                    rgAltKeys.dataBind();
                    rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                //                var scrollArea = $find("<%= rgAltKeys.ClientID %>").GridDataDiv;
                    //                scrollArea.style.height = "30px"
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function BindGrpAltKeyGrid() {
                    var replocid = $find("rgRepLocation").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("rep_loc_id");
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                    setTimeout(function () {
                        PageMethods.GetGrpAltKeys(replocid, rgAltKeys.get_sortExpressions().toString(), rgAltKeys.get_filterExpressions().toList(), GetGrpAltKeySuccess, GetGrpAltKeyFailure);
                    }, 1000);

                }

                function GetGrpAltKeySuccess(result) {
                    if ($find("rgRepLocation").get_masterTableView().get_selectedItems().length != 0 && $find("rgRepLocation").get_masterTableView().get_dataItems().length != 0) {
                        if (currentUpdatedControl == "") {
                            currentUpdatedControl = "tblSetupGroup"
                        }
                        var rgAltKeys = $find("<%= rgAltKeys.ClientID %>").get_masterTableView();
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgAltKeys.set_dataSource(result);
                            rgAltKeys.dataBind();
                            rgAltKeys_OnGridCreated($find("<%= rgAltKeys.ClientID %>"), '');
                            if (document.getElementById("<%= hfGrpAltKeySelectId.ClientID %>").value == "") {
                                rgAltKeys.selectItem(rgAltKeys.get_dataItems()[0].get_element());
                            }
                        }
                        else if (result[0].ErrMsg == "NORECORD") {
                            BindEmptyGrpAltKeyGrid();
                            rgAltKeys.clearSelectedItems();
                        }
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        if (document.getElementById("<%= hfRepLocMode.ClientID %>").value == "EDIT") {
                            showRepLocationWindow();
                        }
                    }
                }

                function GetGrpAltKeyFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                }

                function rgAltKeys_OnGridCreated(sender, args) {
                    if (sender != null) {
                        var scrollArea = sender.GridDataDiv;
                        var dataHeight = sender.get_masterTableView().get_element().clientHeight;
                        if (120 > dataHeight) {
                            scrollArea.style.height = dataHeight + 17 + "px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }
                        else {
                            scrollArea.style.height = 120 + "px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                            $find("<%= rgAltKeys.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                        }

                        if ($find("<%= rgAltKeys.ClientID %>") != null) {
                            if ($find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                                scrollArea.scrollTop = $find("<%= rgAltKeys.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                            }
                        }
                    }
                }


                function rgAltKeys_OnCommand(sender, args) {
                    args.set_cancel(true);
                    if (args.get_commandName() == "Edit") {
                        sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                        AltKeyType = "UPDATE";
                        var AltKeys = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["name"];
                        var effective_date = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["effective_date"];
                        var term_date = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["termination_date"];
                        document.getElementById("<%=hfObjValId.ClientID %>").value = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["obj_val_id"];
                        var EffDate = new Date(effective_date);
                        var termdate = new Date(term_date);
                        $find("<%= rcbAltKeyName.ClientID %>").set_text($find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["name"]);
                        $find("<%= rcbValue.ClientID %>").set_text($find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["obj_cls_value"]);
                        document.getElementById("<%= tdrcbAltKeyName.ClientID %>").style.display = 'none';
                        document.getElementById("<%= tdrcbValue.ClientID %>").style.display = 'none';
                        document.getElementById("<%= tdlblTxtAltKeyName.ClientID %>").style.display = "";
                        document.getElementById("<%= tdlblTxtValue.ClientID %>").style.display = "";
                        var rfvAltKeys = $telerik.findElement(document, "rfvAltKeys");
                        var rfvAltValue = $telerik.findElement(document, "rfvAltValue");
                        ValidatorEnable(rfvAltKeys, false);
                        ValidatorEnable(rfvAltValue, false);
                        document.getElementById("<%= lblTxtAltKeyName.ClientID %>").innerHTML = AltKeys;
                        document.getElementById("<%= lblTxtValue.ClientID %>").innerHTML = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["obj_cls_value"];
                        EditObjInsId = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["obj_ins_id"];
                        $find("<%= rdpAltKyEffDate.ClientID %>").set_selectedDate(EffDate);
                        if (term_date != null) {
                            $find("<%= rdpAltKyTermDate.ClientID %>").set_selectedDate(termdate);
                        }
                        else {
                            $find("<%= rdpAltKyTermDate.ClientID %>").set_selectedDate(null);
                        }
                        if ($find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["notes"] != null) {
                            $find("<%= rtbNotes.ClientID %>").set_value($find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["notes"]);
                        }
                        else {
                            $find("<%= rtbNotes.ClientID %>").set_value("");
                        }
                        $find("<%= rwGrpAltKeys.ClientID %>").set_title("Edit Alt Key: " + AltKeys);
                        $find("<%= rwGrpAltKeys.ClientID %>").show();
                        $find("<%= rdpAltKyEffDate.ClientID %>").get_element().focus();
                    }
                    else if (args.get_commandName() == "Delete") {
                        var AltKeys = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["name"];
                        var obj_ins_id = $find("rgAltKeys").get_masterTableView().get_dataItems()[args.get_commandArgument()].get_dataItem()["obj_ins_id"];
                        if (confirm("Are you sure you want to delete this Alt Key -" + AltKeys + "?") == true) {
                            if (currentUpdatedControl == "") {
                                currentUpdatedControl = "<%= tblGrpAltKeys.ClientID %>";
                                $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                            }
                            PageMethods.insert_update_delete_GrpAltKeys("", "", "", "", "", obj_ins_id, "DELETE", GrpAltKeySaveSuccess, GrpAltKeySaveFailure);
                        }
                    }
                    else if (args.get_commandName() == "Sort" || args.get_commandName() == "Filter") {
                        currentUpdatedControl = "<%= tblGrpAltKeys.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                        if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindGrpAltKeyGrid();
                        }
                        else {
                            BindEmptyGrpAltKeyGrid();
                        }
                    }
                }

                function rgAltKeys_OnRowDataBound(sender, args) {
                    if (document.getElementById("<%= hfGrpAltKeySelectId.ClientID %>").value == args.get_item().get_dataItem().obj_ins_id) {
                        sender.get_masterTableView().selectItem(args.get_item().get_element());
                    }
                }

                function imgAltRefresh_OnClientClick(sender) {
                    if (currentUpdatedControl == "") {
                        currentUpdatedControl = "<%= tblGrpAltKeys.ClientID %>";
                        $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    }
                    if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                        BindGrpAltKeyGrid();
                    }
                    else {
                        BindEmptyGrpAltKeyGrid();
                    }
                    return false;
                }

                function lnkAltKeyFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if ($find("<%= rgRepLocation.ClientID%>").get_masterTableView().get_dataItems().length == 0) {
                            alert("Please select Reporting Location");
                        }
                        else {
                            $find('<%=rgAltKeys.ClientID %>').get_masterTableView().showFilterItem();
                            lnkAltKeyFilter = "N";
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyClearFilter").style.display = "";
                        }
                        return false;
                    }
                    else {
                        $find('<%=rgAltKeys.ClientID %>').get_masterTableView().hideFilterItem();
                        lnkAltKeyFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgAltKeys.ClientID %>").get_element(), "lnkAltKeyClearFilter").style.display = "none";
                        clearAltKeyFilter();
                    }
                    return false;
                }

                function lnkAltKeyClearFilter_OnClientClick(sender) {
                    clearAltKeyFilter();
                    return false;
                }

                function clearAltKeyFilter() {
                    var rgAltKeys = $find("<%= rgAltKeys.ClientID %>");
                    var filterRow = $telerik.$(rgAltKeys.get_element()).find(".rgFilterRow");
                    var Name = $telerik.findElement(filterRow[0], "name");
                    var ObjClsVal = $telerik.findElement(filterRow[0], "obj_cls_value");
                    var notes = $telerik.findElement(filterRow[0], "notes");
                    var Effdate = $telerik.findControl(filterRow[0], "effective_date");
                    var termdate = $telerik.findControl(filterRow[0], "termination_date");

                    rgAltKeys.get_masterTableView().get_filterExpressions().clear();

                    if ((Name.value != "") || (ObjClsVal.value != "") || (notes.value != "") || (Effdate.get_selectedDate() != "") || (termdate.get_selectedDate() != "")) {
                        if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            BindGrpAltKeyGrid();
                        }
                        else {
                            BindEmptyGrpAltKeyGrid();
                        }
                    }
                    Name.value = "";
                    ObjClsVal.value = "";
                    notes.value = "";
                    Effdate.set_selectedDate("");
                    termdate.set_selectedDate("");

                    return false;
                }

                function lnkAddRcd_OnClientClick(sender) {
                    if ($find("<%= rgRepLocation.ClientID %>").get_masterTableView().get_dataItems().length == 0) {
                        alert("Please select a Location or save if this is a new Location");
                        return false;
                    }
                    else {
                        AltKeyType = "INSERT";
                        document.getElementById("<%= tdlblTxtAltKeyName.ClientID %>").style.display = 'none';
                        document.getElementById("<%= tdlblTxtValue.ClientID %>").style.display = 'none';
                        document.getElementById("<%= tdrcbAltKeyName.ClientID %>").style.display = "";
                        document.getElementById("<%= tdrcbValue.ClientID %>").style.display = "";
                        wsBackStage.GetServerCurrentDate(function GetServerCurrentDateSuccess(retDate) {
                            $find("<%= rdpAltKyEffDate.ClientID %>").set_selectedDate(retDate);
                        }, function GetServerCurrentDateFailure(retVal) {
                            alert(retVal.get_message());
                        });   // Added by Santhi on 11-01-2016                     
                        $find("<%= rdpAltKyTermDate.ClientID %>").set_selectedDate(null);
                        $find("<%= rtbNotes.ClientID %>").set_value("");
                        $find("<%= rcbAltKeyName.ClientID %>").set_value("");
                        $find("<%= rcbAltKeyName.ClientID %>").set_text("");
                        $find("<%= rcbValue.ClientID %>").set_value("");
                        $find("<%= rcbValue.ClientID %>").set_text("");
                        var rfvAltKeys = $telerik.findElement(document, "rfvAltKeys");
                        var rfvAltValue = $telerik.findElement(document, "rfvAltValue");
                        ValidatorEnable(rfvAltKeys, true);
                        ValidatorEnable(rfvAltValue, true);
                        document.getElementById("<%=hfAltKeyValue.ClientID %>").value = "";
                        document.getElementById("<%=hfObjValId.ClientID %>").value = "";
                        $find("<%= rwGrpAltKeys.ClientID %>").set_title("Add Alt Key");
                        $find("<%= rwGrpAltKeys.ClientID %>").show();
                        $find("<%= rcbAltKeyName.ClientID %>").get_inputDomElement().focus();
                    }
                    return false;
                }

                function rcbAltKeyName_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfAltKeyValue.ClientID %>").value = sender.get_selectedItem().get_value();
                        $find("<%= rcbValue.ClientID %>").clearSelection();
                    }
                }


                function rcbValue_OnClientItemsRequesting(sender, args) {
                    args.get_context()["obj_cls_id"] = document.getElementById("<%= hfAltKeyValue.ClientID %>").value;
                }


                function rcbValue_OnClientDropDownOpened(sender, args) {
                    sender.requestItems();
                }

                function rcbValue_OnClientItemsRequested(sender, args) {
                    if (sender.get_items().get_count() != 0) {
                        if (sender.get_items().getItem(0).get_text() != "Error" && sender.get_items().getItem(0).get_text() != "Session Expired") {
                            var item = sender.findItemByValue(sender.get_value());
                            if (item != null) {
                                item.select();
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
                                    alert("Problem in getting AltKey Value. Please contact administrator");
                                    return false;
                                }
                            }
                        }
                    }
                }

                function rcbValue_OnClientSelectedIndexChanged(sender, args) {
                    if (sender.get_selectedItem() != null) {
                        document.getElementById("<%=hfObjValId.ClientID %>").value = sender.get_selectedItem().get_value();
                    }

                }

                function rbSaveAltKey_OnClientClicked(sender, args) {
                    var eff_date = "";
                    var term_date = "";
                    var notes = "";
                    var rep_loc_id = "";
                    var obj_val_id = "";
                    currentUpdatedControl = "<%= tblGrpAltKeys.ClientID %>";
                    $find("<%= ralpSetupGroup.ClientID %>").show(currentUpdatedControl);
                    eff_date = $find("<%= rdpAltKyEffDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    if ($find("<%= rdpAltKyTermDate.ClientID %>").get_selectedDate() != null) {
                        term_date = $find("<%= rdpAltKyTermDate.ClientID %>").get_selectedDate().format("MM-dd-yyyy");
                    }
                    else {
                        term_date = "";
                    }
                    notes = $find("<%= rtbNotes.ClientID %>").get_value();
                    rep_loc_id = $find("rgRepLocation").get_masterTableView().get_selectedItems(0)[0].getDataKeyValue("rep_loc_id");
                    obj_val_id = document.getElementById("<%=hfObjValId.ClientID %>").value;
                    PageMethods.insert_update_delete_GrpAltKeys(eff_date, term_date, notes, rep_loc_id, obj_val_id, EditObjInsId, AltKeyType, GrpAltKeySaveSuccess, GrpAltKeySaveFailure);
                    return false;

                }

                function rbSaveAltKey_OnClientClicking(sender, args) {
                    if (!Page_ClientValidate("vgAltKeys")) {
                        args.set_cancel(true);
                        return false;
                    }
                }


                function GrpAltKeySaveSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwGrpAltKeys.ClientID %>").close();
                        document.getElementById("<%= hfGrpAltKeySelectId.ClientID %>").value = result.split("|")[1];
                        BindGrpAltKeyGrid();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                        $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                        currentUpdatedControl = "";
                        return false;
                    }
                }

                function GrpAltKeySaveFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupGroup.ClientID %>").hide(currentUpdatedControl);
                    currentUpdatedControl = "";
                    return false;
                }

                function rbCancelAltKey_OnClientClicked(sender, args) {
                    $find("<%= rwGrpAltKeys.ClientID %>").close();
                }

                var ssn = "";
                function rtbSSN_OnBlur(sender, args) {
                    if ($find("<%= rtbSSN.ClientID%>").get_value() == "")
                        $find("<%= rtbSelName.ClientID%>").set_value("");
                    ssn = $find("<%= rtbSSN.ClientID%>").get_value();
                    PageMethods.GetCount(ssn, GetCountSuccess, GetCountFailure);
                }

                function GetCountSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        if (result.split("|")[1] == 1) {
                            $find("<%= ralpSetupGroup.ClientID %>").show("<%= tblConDetails.ClientID %>");
                            PageMethods.GetSSN(ssn, GetSSNSuccess, GetSSNFailure);

                        }
                        else {
                            ucPartySearch();
                            $find("<%= rtbSSN.ClientID%>").set_value("");
                            $find("<%= rtbSelName.ClientID%>").set_value("");
                            $telerik.findControl(document, "_rtbSSN").set_value(ssn);
                            $find("<%= ucPartySearch.ClientID %>" + "_rbPartyFind")
                            $telerik.findControl(document, "_rbPartyFind").click();
                        }
                    }
                }

                function GetCountFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblConDetails.ClientID %>");
                    return false;
                }

                function GetSSNSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        $telerik.findControl(document, "rtbSelName").set_value(result.split("|")[1]);
                        document.getElementById("<%=hfContactPtyID.ClientID %>").value = result.split("|")[2];

                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblConDetails.ClientID %>");
                }

                function GetSSNFailure(result) {
                    alert(result.get_message());
                    $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblConDetails.ClientID %>");
                    return false;
                }
                // Docebo Changes -- Start //               

                function BindDoceboBranchcode() {
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value != "") {
                        PageMethods.GetDoceboBranchCode(document.getElementById("<%= hfSelectedGrpId.ClientId %>").value, GetDoceboBranchCodeSuccess, DoceboSetupFailure);
                    }
                    else {
                        return false;
                    }
                }

                function GetDoceboBranchCodeSuccess(result) {
                    if (result != "") {
                        document.getElementById("<%= lblBindDoceboBranchCode.ClientID%>").innerHTML = result.split("|")[0];
                        document.getElementById("<%= lblLastAPICallDate.ClientID%>").innerHTML = result.split("|")[1];
                        document.getElementById("<%= lblLastSyncDateVal.ClientID%>").innerHTML = "";
                        document.getElementById("<%= lblLastSyncDate.ClientID%>").style.display = "";
                        document.getElementById("<%= lblLastSyncDateVal.ClientID%>").style.display = "";

                        if (document.getElementById("<%= hfViewContext.ClientId %>").value != "View") {
                            $find("<%= rbCreateClient.ClientID %>").set_visible(false);
                            if (result.split("|")[2] == "") {
                                $find("<%= rbCreateEmployees.ClientID %>").set_visible(true);
                                $find("<%= rbSyncRefresh.ClientID %>").set_visible(false);
                                $find("<%= rbCreateEmployees.ClientID %>").set_text("Create Users for Employee(s)");
                                document.getElementById("<%= lblLastSyncDate.ClientID%>").innerHTML = "Last Synchronized Date: ";
                            }
                            else if (result.split("|")[2] == "COMPLETED") {
                                $find("<%= rbCreateEmployees.ClientID %>").set_visible(true);
                                $find("<%= rbSyncRefresh.ClientID %>").set_visible(false);
                                $find("<%= rbCreateEmployees.ClientID %>").set_text("Synchronize Employee(s)");
                                document.getElementById("<%= lblLastSyncDate.ClientID%>").innerHTML = "Last Synchronized Date: ";
                                document.getElementById("<%= lblLastSyncDateVal.ClientID%>").innerHTML = result.split("|")[3];
                            }
                            else if (result.split("|")[2] == "NEW") {
                                $find("<%= rbCreateEmployees.ClientID %>").set_visible(false);
                                $find("<%= rbSyncRefresh.ClientID %>").set_visible(true);
                                document.getElementById("<%= lblLastSyncDate.ClientID%>").innerHTML = "Synchornizing...";
                            }
                        }

                        else {
                            document.getElementById("<%= lblLastSyncDate.ClientID%>").style.display = "";
                            document.getElementById("<%= lblLastSyncDateVal.ClientID%>").style.display = "";
                            document.getElementById("<%= lblLastSyncDateVal.ClientID%>").innerHTML = "";
                            document.getElementById("<%= lblLastSyncDateVal.ClientID%>").innerHTML = result.split("|")[3];
                        }
                    }
                    else {
                        document.getElementById("<%= lblBindDoceboBranchCode.ClientID%>").innerHTML = "";
                        document.getElementById("<%= lblLastAPICallDate.ClientID%>").innerHTML = "";
                        document.getElementById("<%= lblLastSyncDateVal.ClientID%>").innerHTML = "";
                        document.getElementById("<%= lblLastSyncDate.ClientID%>").style.display = "none";
                        document.getElementById("<%= lblLastSyncDateVal.ClientID%>").style.display = "none";
                        BindEmptyDocebousers();
                        if (document.getElementById("<%= hfViewContext.ClientId %>").value != "View") {
                            $find("<%= rbCreateClient.ClientID %>").set_visible(true);
                            $find("<%= rbCreateEmployees.ClientID %>").set_visible(false);
                            $find("<%= rbSyncRefresh.ClientID %>").set_visible(false);
                        }
                    }
                     GetRoleFlag();
                    BindDoceboPowerUser();
                }

                function GetRoleFlag() {
                    PageMethods.GetRoleFlag(GetRoleFlagSuccess, DoceboSetupFailure);
                    return false;
                }

                function GetRoleFlagSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        document.getElementById("<%= hfUserRole.ClientId %>").value = result.split("|")[1];
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function BindEmptyDocebousers() {
                    var masterTableView = $find("<%= rgSetupDoceboUser.ClientID%>").get_masterTableView();
                    masterTableView.set_virtualItemCount(0);
                    masterTableView.set_dataSource(new Array());
                    masterTableView.dataBind();
                    rgSetupDoceboUser_OnGridCreated($find("<%= rgSetupDoceboUser.ClientID%>"), '');
                    return false;
                }

                function rgSetupDoceboUser_OnCommand(sender, args) {
                    var repLocID, docUserName,portUserID,location;
                    var rgSetupDoceboUser = $find("<%= rgSetupDoceboUser.ClientID %>").get_masterTableView();
                    args.set_cancel(true);
                    if (args.get_commandName() == "Filter" || args.get_commandName() == "Sort" || args.get_commandName() == "PageSize" || args.get_commandName() == "Page") {
                        BindDoceboPowerUser();
                    }
                    if (args.get_commandName() == "Delete") {
                        repLocID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("rep_loc_id");
                        docUserName = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("docebo_user_name");
                        portUserID = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("port_user_id");
                        location = sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("location");
                        if (document.getElementById("<%= hfUserRole.ClientId %>").value == "N") {
                            alert("You are not authorized to make changes.");
                            return false;
                        }
                        else {
                            if (confirm("Are you sure you want to remove the Branch '" + location + "' for Power User - '" + docUserName + "'?")) {
                                $find("<%=ralpSetupGroup.ClientID %>").show("<%= tblDocebouser.ClientID %>");
                                PageMethods.DoceboRemovePowerUser(repLocID, portUserID, DoceboRemovePowerUserSuccess, DoceboSetupFailure);
                                return false;
                            }
                        }
                    }
                }

                function DoceboRemovePowerUserSuccess(result) {
                    $find("<%=ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        BindDoceboPowerUser();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function rgSetupDoceboUser_OnGridCreated(sender, args) {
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
                    var otherControlsHeight = 475;

                    if (browserWinHeight - otherControlsHeight > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                    }
                    else {
                        if (browserWinHeight - otherControlsHeight <= 100)
                            scrollArea.style.height = 100 + "px";
                        else
                            scrollArea.style.height = browserWinHeight - otherControlsHeight + "px";
                    }

                    if ($find("<%= rgSetupDoceboUser.ClientID %>") != null) {
                        if ($find("<%= rgSetupDoceboUser.ClientID %>").get_masterTableView().get_selectedItems().length > 0) {
                            scrollArea.scrollTop = $find("<%= rgSetupDoceboUser.ClientID %>").get_masterTableView().get_selectedItems()[0].get_element().offsetTop;
                        }
                    }
                }

                function BindDoceboPowerUser() {
                    var masterTableView = $find("<%= rgSetupDoceboUser.ClientID%>").get_masterTableView();
                    $find("<%=ralpSetupGroup.ClientID %>").show("<%= tblDocebouser.ClientID %>");
                    PageMethods.GetDoceboPowerUser(masterTableView.get_currentPageIndex(), masterTableView.get_pageSize(), masterTableView.get_sortExpressions().toString(), masterTableView.get_filterExpressions().toList(), document.getElementById("<%= hfSelectedGrpId.ClientId %>").value, GetDoceboPowerUserSuccess, DoceboSetupFailure);
                    return false;
                }

                function GetDoceboPowerUserSuccess(result) {
                    var rgSetupDoceboUser = $find("<%= rgSetupDoceboUser.ClientID %>").get_masterTableView();
                    if (result.length > 0) {
                        if (result[0].ErrMsg == "SUCCESS") {
                            rgSetupDoceboUser.set_virtualItemCount(result[0].RowCount);
                            rgSetupDoceboUser.set_dataSource(result);
                            rgSetupDoceboUser.clearSelectedItems();
                            rgSetupDoceboUser.dataBind();
                            rgSetupDoceboUser.get_dataItems()[0].set_selected(true);
                        }
                        else {
                            alert(result[0].ErrMsg);
                        }
                    }
                    else {
                        BindEmptyDocebousers();
                    }
                    rgSetupDoceboUser_OnGridCreated($find("<%= rgSetupDoceboUser.ClientID%>"), '');
                    $find("<%=ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");

                }

                function DoceboSetupFailure(result) {
                    $find("<%=ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");
                    alert(result.get_message());
                    return false;
                }

                function ibAddDoceboPowerUser(sender) {
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value == "") {
                        alert("Please select a group");
                        return false;
                    }
                    if (document.getElementById("<%= hfUserRole.ClientId %>").value == "N") {
                        alert("You are not authorized to make changes.");
                        return false;
                    }
                    if (document.getElementById("<%= lblBindDoceboBranchCode.ClientID%>").innerHTML == "") {
                        alert("Please create client");
                        return false;
                    }
                        $find("<%= rwDoceboPowerUser.ClientID %>").set_title("Add Docebo Power User");
                        $find("<%= rwDoceboPowerUser.ClientID%>").show();
                        $find("<%= rcbPortalUser.ClientID%>").get_inputDomElement().focus();
                        return false;
                }

                function lnkDoceboFilter_OnClientClick(sender) {
                    if (sender.innerHTML == "Show Filter") {
                        if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value == "") {
                            alert("Please select a Group");
                            return false;
                        }
                        else {
                            $find("<%= rgSetupDoceboUser.ClientID%>").get_masterTableView().showFilterItem();
                            lnkDoceboFilter = "N";
                            sender.innerHTML = "Hide Filter";
                            $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID%>").get_element(), "lnkClearFilter").style.display = "";
                        }
                    }
                    else {
                        $find("<%= rgSetupDoceboUser.ClientID%>").get_masterTableView().hideFilterItem();
                        lnkDoceboFilter = "N";
                        sender.innerHTML = "Show Filter";
                        $telerik.findElement($find("<%= rgSetupDoceboUser.ClientID%>").get_element(), "lnkClearFilter").style.display = "none";
                        clearDoceboFilter();
                    }
                    return false;
                }

                function lnkClearFilter_OnClientClick(sender) {
                    clearDoceboFilter();
                    return false;
                }

                function clearDoceboFilter() {
                    var rgSetupDoceboUser = $find("<%=rgSetupDoceboUser.ClientID %>");
                    var filterRow = $telerik.$(rgSetupDoceboUser.get_element()).find(".rgFilterRow");

                    var username = $telerik.findElement(filterRow[0], "username");
                    var docebo_user_name = $telerik.findElement(filterRow[0], "docebo_user_name");
                    var location = $telerik.findElement(filterRow[0], "location");
                    var docebo_branch_code = $telerik.findElement(filterRow[0], "docebo_branch_code");
                    var description = $telerik.findElement(filterRow[0], "description");
                    rgSetupDoceboUser.get_masterTableView().get_filterExpressions().clear();
                    if (username.value != "" || docebo_user_name.value != "" || location.value !="" || docebo_branch_code.value != "" ||  description.value != "") {
                        BindDoceboPowerUser();
                    }
                    username.value = "";
                    docebo_user_name.value = "";
                    location.value = "";
                    docebo_branch_code.value = "";
                    description.value = "";
                    return false;
                }

                function imgDoceboRefresh_OnClientClick() {
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    else {
                        BindDoceboPowerUser();
                    }
                    return false;
                }

                function rbRWDoceboSave_OnClientClicking(sender, args) {
                    ValidatorEnable(document.getElementById("<%= rfvPortalUser.ClientID %>"), true);
                    if (!Page_ClientValidate("vgDocebousers")) {
                        args.set_cancel(true);
                        return false;
                    }
                    $find("<%= ralpSetupGroup.ClientID %>").show("<%= tblDocebouser.ClientID %>");
                    var portalUserId = $find("<%= rcbPortalUser.ClientID%>").get_value();
                    PageMethods.DoceboAddPowerUser(RepLocList, DoceboAddPowerUserSuccess, DoceboSetupFailure);
                }

                function DoceboAddPowerUserSuccess(result) {
                    $find("<%=ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");
                    if (result.split("|")[0] == "SUCCESS") {
                        $find("<%= rwDoceboPowerUser.ClientID%>").close();
                        alert("Power User(s) created Successfully");
                        BindDoceboPowerUser();
                        return false;
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                }

                function rbRWDoceboCancel_OnClientClicked() {
                  $find("<%= rwDoceboPowerUser.ClientID%>").close();
                }

                function rwDoceboPowerUser_OnClientClose() {
                    $find("<%= rcbPortalUser.ClientID%>").clearSelection();
                    $find("<%= rcbPortalUser.ClientID%>").clearItems();
                    ValidatorEnable(document.getElementById("<%=rfvPortalUser.ClientID %>"), false);
                    $find("<%= rcbPortalUser.ClientID%>").hideDropDown();
                }               

                function rcbPortalUser_OnClientItemsRequesting(sender, args) {
                    args.get_context()["grp_id"] = document.getElementById("<%=hfSelectedGrpId.ClientId %>").value;
                }

                function rcbPortalUser_OnClientItemChecked(sender) {
                    var i = 0;
                    RepLocList = "";
                    for (i = 0; i < sender.get_checkedItems().length; i++) {
                        if (RepLocList == "") {
                            RepLocList = sender.get_checkedItems()[i].get_attributes().getAttribute("rep_loc_id") + "|" + sender.get_checkedItems()[i].get_value() + "|"
                                + sender.get_checkedItems()[i].get_attributes().getAttribute("docebo_user_id");
                        }
                        else {
                            RepLocList = RepLocList + ',' + sender.get_checkedItems()[i].get_attributes().getAttribute("rep_loc_id") + "|" + sender.get_checkedItems()[i].get_value() + "|"
                                + sender.get_checkedItems()[i].get_attributes().getAttribute("docebo_user_id");
                        }
                    }
                }

                function rbCreateClient_OnClientClicked() {
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    if (document.getElementById("<%= hfUserRole.ClientId %>").value == "N") {
                        alert("You are not authorized to make changes.");
                        return false;
                    }
                    else {
                        if (confirm("Are you sure you want to create branch for this group?")) {
                            $find("<%= ralpSetupGroup.ClientID %>").show("<%= tblDocebouser.ClientID %>");
                            PageMethods.DoceboAddClient(document.getElementById("<%= hfSelectedGrpId.ClientId %>").value, DoceboAddClientSuccess, DoceboSetupFailure);
                            return false;
                        }
                    }
                }

                function DoceboAddClientSuccess(result) {
                    if (result.split("|")[0] == "SUCCESS") {
                        BindDoceboBranchcode();
                    }
                    else {
                        alert(result.split("|")[1]);
                    }
                    $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");
                }

                function rbCreateEmployees_OnClientClicked() {
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value == "") {
                        alert("Please select Group");
                        return false;
                    }
                    if (document.getElementById("<%= hfUserRole.ClientId %>").value == "N") {
                        alert("You are not authorized to make changes.");
                        return false;
                    }
                    else {
                        if (confirm("Are you sure you want to create/synchronize employee(s) for this group?")) {
                            $find("<%= ralpSetupGroup.ClientID %>").show("<%= tblDocebouser.ClientID %>");
                            PageMethods.DoceboSyncEmployees(document.getElementById("<%= hfSelectedGrpId.ClientId %>").value, DoceboSyncEmployeesSuccess, DoceboSetupFailure);
                            return false;
                        }
                    }
                }

                function DoceboSyncEmployeesSuccess(result) {
                    $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");
                    if (result == "SUCCESS") {                        
                        $find("<%= rbCreateEmployees.ClientID%>").set_visible(false);
                        $find("<%= rbSyncRefresh.ClientID%>").set_visible(true);
                        document.getElementById("<%= lblLastSyncDate.ClientID%>").innerHTML = "Synchronizing...";
                        document.getElementById("<%= lblLastSyncDateVal.ClientID%>").style.display = "none";
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");
                }  

                function rbSyncRefresh_OnClientClicked() {
                    if (document.getElementById("<%= hfSelectedGrpId.ClientId %>").value != "") {
                        if (document.getElementById("<%= hfUserRole.ClientId %>").value == "N") {
                            alert("You are not authorized to make changes.");
                            return false;
                        }
                        else {
                            $find("<%= ralpSetupGroup.ClientID %>").show("<%= tblDocebouser.ClientID %>");
                            PageMethods.GetDoceboSyncStatus(document.getElementById("<%= hfSelectedGrpId.ClientId %>").value, GetDoceboSyncStatusSuccess, DoceboSetupFailure);
                        }
                    }
                     return false;
                }

                function GetDoceboSyncStatusSuccess(result) {
                    if (result != "") {
                        if (result.split("|")[0] == "COMPLETED") {
                            $find("<%= rbCreateEmployees.ClientID%>").set_visible(true);
                            $find("<%= rbCreateEmployees.ClientID%>").set_text("Synchronize Employee(s)");
                            $find("<%= rbSyncRefresh.ClientID%>").set_visible(false);
                            document.getElementById("<%= lblLastSyncDate.ClientID%>").style.display = "";
                            document.getElementById("<%= lblLastSyncDateVal.ClientID%>").style.display = "";
                            document.getElementById("<%= lblLastSyncDate.ClientID%>").innerHTML = "Last Synchronized Date: ";
                            document.getElementById("<%= lblLastSyncDateVal.ClientID%>").innerHTML = result.split("|")[1];
                        }
                    }
                    else {
                        alert(result);
                    }
                    $find("<%= ralpSetupGroup.ClientID %>").hide("<%= tblDocebouser.ClientID %>");
                }  
                
                // Docebo Changes -- End //    
            </script>
        </telerik:RadScriptBlock>
        <div>
            <table id="tblSetupGroup" cellpadding="0" cellspacing="0" runat="server" width="100%"
                style="table-layout: fixed;">
                <tr>
                    <td>
                        <uc1:ucSearchGroup ID="ucSearchGroup" runat="server" />
                        <asp:HiddenField ID="hfSelectedGrpId" runat="server" />
                        <asp:HiddenField ID="hfGrpMode" runat="server" />
                        <asp:HiddenField ID="hfRepLocId" runat="server" />
                        <asp:HiddenField ID="hfAddID" runat="server" />
                        <asp:HiddenField ID="hfAddrSelectID" runat="server" />
                        <asp:HiddenField ID="hfContactPtyID" runat="server" />
                        <asp:HiddenField ID="hfGrpConSelectId" runat="server" />
                        <asp:HiddenField ID="hfRepLocConInofSelectId" runat="server" />
                        <asp:HiddenField ID="hfGrpPortLnkSelectId" runat="server" />
                        <asp:HiddenField ID="hfAltKeyValue" runat="server" />
                        <asp:HiddenField ID="hfObjValId" runat="server" />
                        <asp:HiddenField ID="hfGrpAltKeySelectId" runat="server" />
                        <asp:HiddenField ID="hfRepLocMode" runat="server" />
                        <asp:HiddenField ID="hfExecuteCount" runat="server" />
                        <asp:HiddenField ID="hfSelAttRepLocID" runat="server" />
                        <asp:HiddenField ID="hfViewContext" runat="server" />
                        <asp:HiddenField ID="hfUserRole" runat="server" />
                    </td>
                </tr>
                <tr>
                    <td style="width: 100%">
                        <table id="tblGroupDtl" runat="server" cellpadding="0" cellspacing="0" style="table-layout: fixed; width: 100%">
                            <tr>
                                <td valign="top" style="width: 5%">
                                    <table>
                                        <tr>
                                            <td valign="middle">
                                                <asp:ImageButton ID="imgbtnFind" runat="server" ImageUrl="~/Picture/FindImage.jpg"
                                                    ToolTip="Search Group" TabIndex="0" Style="cursor: pointer" Width="20px" Height="20px"
                                                    OnClientClick="return imgbtnFind_OnClientClick(this)" />
                                            </td>
                                            <td>
                                                <asp:ImageButton ID="imgbtnAdd" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    ToolTip="Add Group" Width="18px" Height="18px" OnClientClick="return imgbtnSetAdd_OnClientClick(this)" />
                                            </td>
                                        </tr>
                                        <tr style="padding-top: 5px;">
                                            <td valign="middle">
                                                <asp:ImageButton ID="imgNotes" runat="server" ImageUrl="~/Picture/Notes.png" Width="18px"
                                                    ToolTip="Notes" Height="18px" OnClientClick="return imgNotes_OnClientClick(this);" />
                                                <asp:ImageButton ID="imgWarnNotes" runat="server" ImageUrl="~/Picture/Warnnotes.png" Width="18px" Height="18px" ToolTip="Warn Notes" Style="display: none" OnClientClick="return imgNotes_OnClientClick(this);" />
                                            </td>
                                            <td>
                                                <asp:ImageButton ID="imgAttach" runat="server" ImageUrl="~/Picture/paper_clip.png"
                                                    Width="18px" ToolTip="Attachments" Height="18px" OnClientClick="return imgAttach_OnClientClick(this);" />
                                            </td>

                                        </tr>
                                    </table>
                                </td>
                                <td style="padding-left: 8px">
                                    <div>
                                        <table id="tblrgGroups" runat="server" style="table-layout: fixed; width: 98%" cellpadding="0"
                                            cellspacing="0">
                                            <tr>
                                                <td>
                                                    <telerik:RadGrid ID="rgGroups" runat="server" AllowSorting="false" AutoGenerateColumns="False"
                                                        GridLines="None" Width="100%">
                                                        <ClientSettings>
                                                            <Selecting AllowRowSelect="false" />
                                                            <Scrolling FrozenColumnsCount="1" />
                                                            <ClientEvents OnCommand="rgGroups_OnCommand" OnRowDataBound="rgGroups_OnRowDataBound" />
                                                        </ClientSettings>
                                                        <MasterTableView EditMode="InPlace" CommandItemDisplay="None" Width="100%" ClientDataKeyNames="grp_id,grp_num,name,cobra_admin,tax_id,school_flag,k_12_flag,corporate_flag,mpi_c_code,mbi_grp_num">
                                                            <NoRecordsTemplate>
                                                                <div align="left" style="width: 100%">
                                                                    <telerik:RadComboBox ID="rcbGroups" runat="server" AppendDataBoundItems="true"
                                                                        Width="150px" DropDownWidth="400px" OnClientSelectedIndexChanged="rcbGrp_OnClientSelectedIndexChanged"
                                                                        OnClientKeyPressing="rcbGrp_OnClientKeyPressing" OnClientSelectedIndexChanging="rcbGrp_OnClientSelectedIndexChanging"
                                                                        OnClientItemsRequesting="rcbGrp_OnClientItemsRequesting" OnClientItemsRequested="rcbGrp_OnClientItemsRequested"
                                                                        EnableTextSelection="true" TabIndex="1" AutoPostBack="false" EnableLoadOnDemand="true"
                                                                        HighlightTemplatedItems="true" MarkFirstMatch="true" Filter="StartsWith" OnClientDropDownOpening="rcbGrp_OnClientDropDownOpening">
                                                                        <HeaderTemplate>
                                                                            <table>
                                                                                <tr>
                                                                                    <td align="left" style="width: 80px;">
                                                                                        <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                                    </td>
                                                                                    <td align="left">
                                                                                        <asp:Label ID="lblGroupName" runat="server" Text="Name">
                                                                                        </asp:Label>
                                                                                    </td>
                                                                                </tr>
                                                                            </table>
                                                                        </HeaderTemplate>
                                                                        <ClientItemTemplate>
                                                                           <table >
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
                                                                </div>
                                                            </NoRecordsTemplate>
                                                            <Columns>
                                                                <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                    CancelText="Cancel" UniqueName="EditCommandColumn">
                                                                    <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="25px" Wrap="false" />
                                                                </telerik:GridEditCommandColumn>
                                                                <telerik:GridTemplateColumn DataField="grp_num" UniqueName="grp_num" HeaderText="Group Num"
                                                                    HeaderStyle-Font-Bold="true">
                                                                    <ItemTemplate>
                                                                        <telerik:RadComboBox ID="rcbGroup" runat="server" AppendDataBoundItems="true" EmptyMessage=""
                                                                            OnClientSelectedIndexChanging="rcbGrp_OnClientSelectedIndexChanging" Width="150px"
                                                                            DropDownWidth="400px" OnClientItemsRequested="rcbGrp_OnClientItemsRequested"
                                                                            OnClientKeyPressing="rcbGrp_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbGrp_OnClientSelectedIndexChanged"
                                                                            OnClientItemsRequesting="rcbGrp_OnClientItemsRequesting" TabIndex="1" AutoPostBack="false"
                                                                            EnableLoadOnDemand="true" Filter="StartsWith" EnableTextSelection="true" MarkFirstMatch="true"
                                                                            ChangeTextOnKeyBoardNavigation="true" OnClientDropDownOpening="rcbGrp_OnClientDropDownOpening">
                                                                            <HeaderTemplate>
                                                                                <table>
                                                                                    <tr>
                                                                                        <td align="left" style="width: 80px;">
                                                                                            <asp:Label ID="lblGroupNum" runat="server" Text="Group Num"></asp:Label>
                                                                                        </td>
                                                                                        <td align="left">
                                                                                            <asp:Label ID="lblGroupName" runat="server" Text="Name">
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
                                                                    </ItemTemplate>
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="10%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                                                </telerik:GridTemplateColumn>
                                                                <telerik:GridBoundColumn DataField="name" UniqueName="name" HeaderText="Name" HeaderStyle-Font-Bold="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="20%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="20%" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="cobra_admin" UniqueName="cobraAdmin" HeaderText="Cobra Admin"
                                                                    HeaderStyle-Font-Bold="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="20%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="20%" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="tax_id" HeaderText="Tax ID" UniqueName="taxId"
                                                                    HeaderStyle-Font-Bold="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="10%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridCheckBoxColumn DataField="school_flag" HeaderText="School?" UniqueName="SchFlag"
                                                                    HeaderStyle-Font-Bold="true" Display="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" />
                                                                </telerik:GridCheckBoxColumn>
                                                                <telerik:GridCheckBoxColumn DataField="k_12_flag" HeaderText="K-12?" UniqueName="K12Flag"
                                                                    HeaderStyle-Font-Bold="true" Display="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" Wrap="false" />
                                                                </telerik:GridCheckBoxColumn>
                                                                <telerik:GridCheckBoxColumn DataField="corporate_flag" HeaderText="Corporate?" UniqueName="CorporateFlag"
                                                                    HeaderStyle-Font-Bold="true" Display="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="5%" />
                                                                </telerik:GridCheckBoxColumn>
                                                                <telerik:GridBoundColumn DataField="mpi_c_code" HeaderText="MPI C Code" UniqueName="mpiccode"
                                                                    HeaderStyle-Font-Bold="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="10%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridBoundColumn DataField="mbi_grp_num" HeaderText="MBI Grp Num" UniqueName="mbigrpnum"
                                                                    HeaderStyle-Font-Bold="true">
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="10%" Wrap="false" />
                                                                    <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10%" />
                                                                </telerik:GridBoundColumn>
                                                                <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                    UniqueName="DeleteColumn">
                                                                    <HeaderStyle Wrap="false" />
                                                                    <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                                                </telerik:GridButtonColumn>
                                                            </Columns>
                                                        </MasterTableView>
                                                    </telerik:RadGrid>
                                                </td>
                                            </tr>
                                        </table>
                                    </div>
                                </td>
                            </tr>
                        </table>
                    </td>
                </tr>
                <tr>
                    <td style="padding-top: 1px;">
                        <telerik:RadGrid ID="rgRepLocation" runat="server" AllowSorting="True" AutoGenerateColumns="False"
                            PagerStyle-AlwaysVisible="true" AllowPaging="true" GridLines="None" Width="100%"
                            AllowFilteringByColumn="true">
                            <ClientSettings AllowKeyboardNavigation="false" EnablePostBackOnRowClick="false">
                                <Selecting AllowRowSelect="true" />
                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="5" ScrollHeight="200px" />
                                <ClientEvents OnGridCreated="rgRepLocation_GridCreated" OnCommand="rgRepLocation_OnCommand"
                                    OnRowDataBound="rgRepLocation_OnRowDataBound" OnRowSelected="rgRepLocation_OnRowSelected" />
                            </ClientSettings>
                            <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" TableLayout="Fixed"
                                AllowPaging="true" ClientDataKeyNames="rep_loc_id,adh_inv_comp_id" CommandItemDisplay="Top">
                                <CommandItemSettings AddNewRecordText="Add Benefit Billing Location" />
                                <CommandItemTemplate>
                                    <table id="tblRepCmItmTmplte" runat="server" width="100%">
                                        <tr>
                                            <td style="width: 20px">
                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                    OnClientClick=" return imgAddRepLocRecord_OnClientClick(this);" ToolTip="Add Benefit Billing Location" />
                                            </td>
                                            <td style="white-space: nowrap;">
                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRepLocRecord_OnClientClick(this);"
                                                    Text="Add Benefit Billing Location" SkinID="NoBold"></asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                <asp:LinkButton ID="lnkRptClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                    OnClientClick="return lnkRptClearFilter_OnClientClick(this);">
                                                </asp:LinkButton>
                                            </td>
                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                <asp:LinkButton ID="lnkRptShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                    OnClientClick="return lnkRptShowFilter_OnClientClick(this);"></asp:LinkButton>
                                            </td>
                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                <asp:ImageButton ID="imgeRepLocRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgeRepLocRefresh_OnClientClick(this);" />
                                            </td>
                                        </tr>
                                    </table>
                                </CommandItemTemplate>
                                <CommandItemSettings AddNewRecordText="Add Benefit Billing Location" />
                                <Columns>
                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                        CancelText="Cancel" UniqueName="EditCommandColumn">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                    </telerik:GridEditCommandColumn>
                                    <telerik:GridTemplateColumn HeaderText="" ItemStyle-VerticalAlign="Top" UniqueName="RepAttachmentColumn"
                                        AllowFiltering="false" AllowSorting="false">
                                        <ItemTemplate>
                                            <asp:ImageButton ID="imgRepAttachment" runat="server" ToolTip="Attachments" ImageUrl="~/Picture/paper_clip.png"
                                                CommandName="RepAttachment" Width="18px" Height="18px" OnClientClick="return imgRepAttachment_OnClientClick(this);" />
                                        </ItemTemplate>
                                        <HeaderStyle VerticalAlign="Top" Wrap="false" Width="50px"></HeaderStyle>
                                        <ItemStyle HorizontalAlign="Center" Wrap="false" Width="50px" />
                                    </telerik:GridTemplateColumn>
                                    <telerik:GridBoundColumn DataField="rep_loc_code" SortExpression="rep_loc_code" UniqueName="rep_loc_code"
                                        HeaderText="Location" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-VerticalAlign="Top" ItemStyle-VerticalAlign="Top" ItemStyle-Width="130px"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-Width="130px">
                                        <HeaderStyle HorizontalAlign="Center" />
                                        <ItemStyle HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="description" SortExpression="description" UniqueName="description"
                                        HeaderText="Description" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-VerticalAlign="Top" ItemStyle-VerticalAlign="Top" ItemStyle-Width="165px"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-Width="165px"
                                        ItemStyle-Wrap="false">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridCheckBoxColumn HeaderText="Bill?" HeaderStyle-VerticalAlign="Top" HeaderStyle-HorizontalAlign="Center"
                                        HeaderStyle-Wrap="false" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                        UniqueName="billable_flag" AllowSorting="true" DataField="billable_flag" SortExpression="billable_flag"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="30px"
                                        FilterControlAltText="Filter billable_flag column" HeaderStyle-Font-Bold="true"
                                        HeaderStyle-Width="80px">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbBillFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("billable_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbBillFlg_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbBillFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbBillFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("billable_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("billable_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridBoundColumn DataField="parent_rep_loc_code" SortExpression="parent_rep_loc_code"
                                        FilterControlAltText="Filter parent_rep_loc_code column" UniqueName="BranchOf"
                                        HeaderText="Branch of" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Font-Bold="true"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-VerticalAlign="Top"
                                        ItemStyle-VerticalAlign="Top" HeaderStyle-Width="125px">
                                    </telerik:GridBoundColumn>
                                    <%--<telerik:GridTemplateColumn HeaderText="Census By Dept?" FilterControlWidth="80px" DataField="bil_census_by_client_dept_flag" UniqueName="CensusByDept"
                                        SortExpression="bil_census_by_client_dept_flag" CurrentFilterFunction="StartsWith" AllowFiltering="true" AndCurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="8%" />
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="8%" />
                                        <ItemTemplate>
                                            <asp:CheckBox ID="cbCensusByDept" runat="server" Width="8%" Enabled="false" />
                                        </ItemTemplate>
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCensusByDept" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("CensusByDept").CurrentFilterValue %>'
                                                Width="80%" OnClientSelectedIndexChanged="rcbCensusByDept_OnClientSelectedIndexChanged"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>bil_census_by_client_dept_flag
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbAllowCustomizationFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbCensusByDept_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("CensusByDept", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("CensusByDept", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridTemplateColumn>--%>
                                    <telerik:GridCheckBoxColumn HeaderText="Census By Dept?" HeaderStyle-VerticalAlign="Top"
                                        FilterControlWidth="30px" UniqueName="bil_census_by_client_dept_flag" HeaderStyle-HorizontalAlign="Center"
                                        DataField="bil_census_by_client_dept_flag" ItemStyle-VerticalAlign="Top" HeaderStyle-Wrap="true"
                                        AllowSorting="true" SortExpression="bil_census_by_client_dept_flag" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" HeaderStyle-Width="80px" ItemStyle-Wrap="false"
                                        HeaderStyle-Font-Bold="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCensusByDept" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("bil_census_by_client_dept_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbCensusByDept_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbCensusByDep" runat="server">
                                                <script type="text/javascript">
                                                    function rcbCensusByDept_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("bil_census_by_client_dept_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("bil_census_by_client_dept_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridCheckBoxColumn HeaderText="Rte Brk?" HeaderStyle-VerticalAlign="Top"
                                        FilterControlWidth="30px" UniqueName="RteBrk" HeaderStyle-HorizontalAlign="Center"
                                        DataField="bil_rate_break" ItemStyle-VerticalAlign="Top" HeaderStyle-Wrap="true"
                                        AllowSorting="true" SortExpression="bil_rate_break" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" HeaderStyle-Width="80px" ItemStyle-Wrap="false"
                                        HeaderStyle-Font-Bold="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbRteBrkFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("RteBrk").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbRteBrkFlg_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbRteBrkFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbRteBrkFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("RteBrk", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("RteBrk", args.get_item().get_value(), "EqualTo");
                                                    }                                                  
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridCheckBoxColumn HeaderText="Cen Brk?" HeaderStyle-VerticalAlign="Top"
                                        UniqueName="CenBrk" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Wrap="true"
                                        FilterControlWidth="30px" ItemStyle-VerticalAlign="Top" ItemStyle-Wrap="false"
                                        AllowSorting="true" SortExpression="bil_census_break" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" DataField="bil_census_break" HeaderStyle-Width="80px"
                                        HeaderStyle-Font-Bold="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCenBrkFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("CenBrk").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbCenBrkFlg_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbCenBrkFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbCenBrkFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("CenBrk", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("CenBrk", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridCheckBoxColumn HeaderText="Dept Sum?" HeaderStyle-VerticalAlign="Top"
                                        AllowSorting="true" FilterControlWidth="30px" UniqueName="rep_loc_summary_flag"
                                        HeaderStyle-HorizontalAlign="Center" SortExpression="rep_loc_summary_flag" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" DataField="rep_loc_summary_flag" HeaderStyle-Wrap="true"
                                        ItemStyle-VerticalAlign="Top" HeaderStyle-Width="80px" ItemStyle-Wrap="false"
                                        HeaderStyle-Font-Bold="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbDeptSumFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("rep_loc_summary_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbDeptSumFlg_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbDeptSumFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbDeptSumFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("rep_loc_summary_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("rep_loc_summary_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridCheckBoxColumn HeaderText="Show Adj?" HeaderStyle-VerticalAlign="Top"
                                        UniqueName="show_adj_details_flag" SortExpression="show_adj_details_flag" DataField="show_adj_details_flag"
                                        FilterControlWidth="30px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-Wrap="true"
                                        ItemStyle-VerticalAlign="Top" HeaderStyle-Width="80px" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" AllowSorting="true" ItemStyle-Wrap="false"
                                        HeaderStyle-Font-Bold="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbShowAdjFlg" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("show_adj_details_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbShowAdjFlg_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbShowAdjFlg" runat="server">
                                                <script type="text/javascript">
                                                    function rcbShowAdjFlg_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("show_adj_details_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("show_adj_details_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridBoundColumn DataField="interface_pty_num" SortExpression="interface_pty_num"
                                        UniqueName="InterfacePtyNum" HeaderStyle-VerticalAlign="Top" HeaderText="Interface Pty Num"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderStyle-HorizontalAlign="Center"
                                        HeaderStyle-Font-Bold="true" HeaderStyle-Wrap="true" HeaderStyle-Width="125px">
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridCheckBoxColumn HeaderText="COBRA?" HeaderStyle-VerticalAlign="Top" UniqueName="COBRA"
                                        DataField="cobra_flag" HeaderStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                        SortExpression="cobra_flag" HeaderStyle-Wrap="true" FilterControlWidth="30px"
                                        AllowSorting="true" HeaderStyle-Width="80px" ItemStyle-Wrap="false" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" HeaderStyle-Font-Bold="true">
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbCobraFlag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("show_adj_details_flag").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbCobraFlag_OnClientSelectedIndexChanged" Width="100%"
                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbCobraFlag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbCobraFlag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("COBRA", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("COBRA", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridCheckBoxColumn HeaderText="Portal?" HeaderStyle-VerticalAlign="Top"
                                        AllowSorting="true" DataField="portal_view_flag" UniqueName="portal_view_flag"
                                        HeaderStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" FilterControlWidth="30px"
                                        HeaderStyle-Wrap="true" SortExpression="portal_view_flag" AutoPostBackOnFilter="true"
                                        CurrentFilterFunction="StartsWith" HeaderStyle-Width="80px" ItemStyle-Wrap="false"
                                        HeaderStyle-Font-Bold="true">
                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                        <FilterTemplate>
                                            <telerik:RadComboBox ID="rcbPortalFlag" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("COBRA").CurrentFilterValue %>'
                                                OnClientSelectedIndexChanged="rcbGrpPortalFlag_OnClientSelectedIndexChanged"
                                                Width="100%" MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <Items>
                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                </Items>
                                            </telerik:RadComboBox>
                                            <telerik:RadScriptBlock ID="rsbPortalFlag" runat="server">
                                                <script type="text/javascript">
                                                    function rcbGrpPortalFlag_OnClientSelectedIndexChanged(sender, args) {
                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                        if (args.get_item().get_value() == "All")
                                                            tableView.filter("portal_view_flag", args.get_item().get_value(), "NoFilter");
                                                        else
                                                            tableView.filter("portal_view_flag", args.get_item().get_value(), "EqualTo");
                                                    }
                                                </script>
                                            </telerik:RadScriptBlock>
                                        </FilterTemplate>
                                    </telerik:GridCheckBoxColumn>
                                    <telerik:GridDateTimeColumn DataField="balance_forward_date" HeaderText="Balance Fwd Dt"
                                        DataFormatString="{0:MM-dd-yyyy}" FilterControlWidth="70%" HeaderStyle-Width="120px"
                                        DataType="System.DateTime" PickerType="None" SortExpression="balance_forward_date"
                                        FilterDateFormat="MM-dd-yyyy" UniqueName="BalFwdDt" ItemStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true"
                                        ItemStyle-Wrap="false">
                                    </telerik:GridDateTimeColumn>
                                    <telerik:GridBoundColumn DataField="balance_forward_adj_amt" SortExpression="balance_forward_adj_amt"
                                        DataFormatString="{0:n2}" UniqueName="BalFwdAdjAmt" HeaderText="Bal Fwd Adj Amt"
                                        HeaderStyle-HorizontalAlign="Center" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                        HeaderStyle-Font-Bold="true" DataType="System.Decimal" HeaderStyle-VerticalAlign="Top"
                                        HeaderStyle-Width="125px" ItemStyle-HorizontalAlign="Right" ItemStyle-VerticalAlign="Top">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="bal_fwd_curr_month_day" SortExpression="bal_fwd_curr_month_day"
                                        UniqueName="BalFwdEndDay" HeaderText="Bal Fwd End Day" HeaderStyle-HorizontalAlign="Center"
                                        HeaderStyle-Font-Bold="true" HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="125px"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" ItemStyle-VerticalAlign="Top"
                                        ItemStyle-HorizontalAlign="Right">
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="bill_rep_loc_code" SortExpression="bill_rep_loc_code"
                                        UniqueName="BillLocation" HeaderText="Bill Location" HeaderStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter bill_rep_loc_code column"
                                        HeaderStyle-Font-Bold="true" HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="125px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="company_name" SortExpression="company_name"
                                        UniqueName="CompanyName" HeaderText="Company Name" HeaderStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter company_name column"
                                        HeaderStyle-Font-Bold="true" HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="125px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridBoundColumn DataField="docebo_branch_code" SortExpression="docebo_branch_code"
                                        UniqueName="docebo_branch_code" HeaderText="Docebo Branch Code" HeaderStyle-HorizontalAlign="Center"
                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlAltText="Filter docebo_branch_code column"
                                        HeaderStyle-Font-Bold="true" HeaderStyle-VerticalAlign="Top" HeaderStyle-Width="125px">
                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                    </telerik:GridBoundColumn>
                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                        UniqueName="DeleteRepLoc">
                                        <HeaderStyle Wrap="false" Width="50px" />
                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" />
                                    </telerik:GridButtonColumn>
                                </Columns>
                            </MasterTableView>
                        </telerik:RadGrid>
                    </td>
                </tr>
                <tr>
                    <td style="width: 100%">
                        <table id="tblTabDtls" runat="server" width="100%" cellpadding="0" cellspacing="0"
                            style="table-layout: fixed;">
                            <tr>
                                <td style="width: 100%">
                                    <table>
                                        <tr>
                                            <td>
                                                <telerik:RadTabStrip ID="rtsGroupModule" runat="server" MultiPageID="rmpGroupModule"
                                                    OnClientTabSelecting="rtsGroupModule_OnClientTabSelecting" Width="100%" OnClientTabSelected="rtsGroupModule_OnClientTabSelected"
                                                    SelectedIndex="0" AutoPostBack="false">
                                                    <Tabs>
                                                        <telerik:RadTab Text="Address" runat="server" PageViewID="rpvAddress" Value="GRPADDRESS"
                                                            Selected="true">
                                                        </telerik:RadTab>
                                                        <telerik:RadTab Text="Contacts" runat="server" PageViewID="rpvContacts" Value="GRPCONTACT">
                                                        </telerik:RadTab>
                                                        <telerik:RadTab Text="Alt Keys" runat="server" PageViewID="rpvAltKeys" Value="GRPALTKEYS">
                                                        </telerik:RadTab>
                                                        <telerik:RadTab Text="Customer Service" runat="server" PageViewID="rpvCustomerService"
                                                            Value="GRPCUSTSERV">
                                                        </telerik:RadTab>
                                                        <telerik:RadTab Text="Provided Services" runat="server" PageViewID="rpvProvidedServices"
                                                            Value="GRPPROVSERV">
                                                        </telerik:RadTab>
                                                        <telerik:RadTab Text="Portal Links" runat="server" PageViewID="rpvPortalLinks" Value="GRPPORTLINK">
                                                        </telerik:RadTab>
                                                        <telerik:RadTab Text="Docebo" runat="server" PageViewID="rpvDoceboUsers" Value="GRPDOCEBO">
                                                        </telerik:RadTab>
                                                    </Tabs>
                                                </telerik:RadTabStrip>
                                                <telerik:RadMultiPage ID="rmpGroupModule" runat="server" SelectedIndex="0">
                                                    <telerik:RadPageView ID="rpvAddress" runat="server" Width="100%">
                                                        <div id="divGrpAddress" runat="server">
                                                            <table id="tblGrpAddress" runat="server" width="100%" style="table-layout: fixed"
                                                                cellpadding="0" cellspacing="0">
                                                                <tr>
                                                                    <td>
                                                                        <telerik:RadGrid ID="rgAddress" runat="server" GridLines="None" GroupPanelPosition="Top"
                                                                            AllowFilteringByColumn="true" ResolvedRenderMode="Classic" Width="100%" PageSize="20"
                                                                            AllowSorting="true">
                                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                                <Scrolling UseStaticHeaders="true" AllowScroll="true" FrozenColumnsCount="4" SaveScrollPosition="true"
                                                                                    ScrollHeight="200px" />
                                                                                <ClientEvents OnGridCreated="rgAddress_GridCreated" OnRowDataBound="rgAddress_OnRowDataBound"
                                                                                    OnCommand="rgAddress_OnCommand" />
                                                                                <Selecting AllowRowSelect="true" EnableDragToSelectRows="true" />
                                                                            </ClientSettings>
                                                                            <ValidationSettings ValidationGroup="vgAddress" />
                                                                            <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" CommandItemDisplay="Top"
                                                                                ClientDataKeyNames="addID,addTypeCode">
                                                                                <CommandItemSettings AddNewRecordText="Add Address" />
                                                                                <NoRecordsTemplate>
                                                                                    <left>
                                                                                 No records to display
                                                                                 </left>
                                                                                </NoRecordsTemplate>
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td style="width: 20px">
                                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                    ToolTip="Add Address" CommandName="InitInsert" OnClientClick="return lnkAddBtn_OnClientClick (this);" />
                                                                                            </td>
                                                                                            <td style="white-space: nowrap">
                                                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" Text="Add Address" ForeColor="White"
                                                                                                    CommandName="InitInsert" OnClientClick="return lnkAddBtn_OnClientClick (this);"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                                <asp:LinkButton ID="lnkAddClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkAddClearFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                                <asp:LinkButton ID="lnkAddShowFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkAddShowFilter_OnClientClick(this);"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap">
                                                                                                <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    OnClientClick="return imgAddressRefresh_OnClientClick(this);" Width="18px" Height="18px"
                                                                                                    ToolTip="Refresh" CommandName="RebindGrid" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                                        CancelText="Cancel" UniqueName="AdrEditCmdClmn">
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="50px" />
                                                                                    </telerik:GridEditCommandColumn>
                                                                                    <telerik:GridBoundColumn DataField="addID" FilterControlAltText="Filter addID  column"
                                                                                        HeaderText="Add ID" SortExpression="addID" UniqueName="addID" Display="false">
                                                                                        <HeaderStyle Width="0px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="0px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="addTypeCode" FilterControlAltText="Filter addTypeCode  column"
                                                                                        HeaderText="Address Type" SortExpression="addTypeCode" UniqueName="addTypeCode"
                                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="85%">
                                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="address_1" FilterControlAltText="Filter address_1 column"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="90%" HeaderText="Address"
                                                                                        AutoPostBackOnFilter="true" SortExpression="address_1" UniqueName="address_1">
                                                                                        <HeaderStyle Width="260px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="260px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="address_2" FilterControlAltText="Filter address_2  column"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="85%" HeaderText="Address 2"
                                                                                        AutoPostBackOnFilter="true" SortExpression="address_2" UniqueName="address_2">
                                                                                        <HeaderStyle Width="200px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="200px" HorizontalAlign="Left" VerticalAlign="top" Wrap="true" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="city" FilterControlAltText="Filter city  column"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="85%" HeaderText="City"
                                                                                        AutoPostBackOnFilter="true" SortExpression="city" UniqueName="city">
                                                                                        <HeaderStyle Width="160px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="160px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="state" FilterControlAltText="Filter state  column"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="68%" HeaderText="State"
                                                                                        AutoPostBackOnFilter="true" SortExpression="state" UniqueName="state">
                                                                                        <HeaderStyle Width="60px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="60px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="zip" FilterControlAltText="Filter zip  column"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="75%" HeaderText="Zip"
                                                                                        AutoPostBackOnFilter="true" SortExpression="zip" UniqueName="zip">
                                                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="False" />
                                                                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="False" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="effectivaDate" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        HeaderStyle-Width="120px" DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="effectivaDate"
                                                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="effectivaDate" ItemStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridCheckBoxColumn DataField="activeFlag" FilterControlAltText="Filter activeFlag column"
                                                                                        CurrentFilterFunction="StartsWith" HeaderText="Active?" SortExpression="activeFlag"
                                                                                        AutoPostBackOnFilter="true" UniqueName="activeFlag">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="75px" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="75px" />
                                                                                        <FilterTemplate>
                                                                                            <telerik:RadComboBox ID="rcbActiveFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("activeFlag").CurrentFilterValue %>'
                                                                                                OnClientSelectedIndexChanged="rcbActiveFlg_OnClientSelectedIndexChanged" Width="100%"
                                                                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                                                                <Items>
                                                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                                                </Items>
                                                                                            </telerik:RadComboBox>
                                                                                            <telerik:RadScriptBlock ID="rsbActiveFlg" runat="server">
                                                                                                <script type="text/javascript">
                                                                                                    function rcbActiveFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                                        if (args.get_item().get_value() == "All")
                                                                                                            tableView.filter("activeFlag", args.get_item().get_value(), "NoFilter");
                                                                                                        else
                                                                                                            tableView.filter("activeFlag", args.get_item().get_value(), "EqualTo");
                                                                                                    }
                                                                                                </script>
                                                                                            </telerik:RadScriptBlock>
                                                                                        </FilterTemplate>
                                                                                    </telerik:GridCheckBoxColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="terminationDate" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        FilterControlWidth="70%" HeaderStyle-Width="120px" DataType="System.DateTime"
                                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo" PickerType="None"
                                                                                        SortExpression="terminationDate" FilterDateFormat="MM-dd-yyyy" UniqueName="terminationDate"
                                                                                        ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                        UniqueName="DeleteAddress">
                                                                                        <HeaderStyle Width="50px" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" Wrap="false" />
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </telerik:RadPageView>
                                                    <telerik:RadPageView ID="rpvContacts" runat="server" Width="100%">
                                                        <div id="divGrpContacts" runat="server">
                                                            <table id="tblGrpContacts" runat="server" width="100%" cellpadding="0" cellspacing="0">
                                                                <tr>
                                                                    <td>
                                                                        <telerik:RadGrid ID="rgContacts" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                                            ResolvedRenderMode="Classic" AllowAutomaticUpdates="True" AllowSorting="True"
                                                                            AutoGenerateColumns="False" Width="100%" AllowFilteringByColumn="true" GroupPanelPosition="Top">
                                                                            <ValidationSettings ValidationGroup="vgContacts" />
                                                                            <ClientSettings EnablePostBackOnRowClick="false" ClientEvents-OnCommand="rgContacts_OnCommand">
                                                                                <Selecting AllowRowSelect="true" />
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                <ClientEvents OnGridCreated="rgContacts_GridCreated" OnRowSelected="rgContacts_OnRowSelected"
                                                                                    OnRowDataBound="rgContacts_OnRowDataBound" />
                                                                            </ClientSettings>
                                                                            <MasterTableView EditMode="InPlace" DataKeyNames="ConID,ConTypID" ClientDataKeyNames="ConID,ConTypID,PlnID,ConTypCode,ContactPtyID"
                                                                                AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top">
                                                                                <CommandItemSettings AddNewRecordText="Add Contact" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblAdrCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td style="width: 20px">
                                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                    ToolTip="Add Contact" OnClientClick=" return imgAddRecordCon_OnClientClick(this);"
                                                                                                    CommandName="InitInsert" />
                                                                                            </td>
                                                                                            <td style="white-space: nowrap;">
                                                                                                <asp:LinkButton ID="lnkAddBtn" CommandName="InitInsert" OnClientClick="return imgAddRecordCon_OnClientClick(this);"
                                                                                                    runat="server" Text="Add Contact" SkinID="NoBold"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                                <asp:LinkButton ID="lnkContClearFilter" runat="server" Text="Clear Filter" Style="display: none"
                                                                                                    OnClientClick="return lnkContClearFilter_OnClientClick(this);" CommandName="ClearFilter">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                                <asp:LinkButton ID="lnkContactLnkFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkConShowFilter_OnClientClick(this);"
                                                                                                    CommandName="ShowFilter">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgConRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgConRefresh_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" UniqueName="ContactEdit"
                                                                                        InsertText="Save" UpdateText="Update">
                                                                                        <HeaderStyle Width="10px" Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Center" Width="10px" VerticalAlign="Top" Wrap="false" />
                                                                                    </telerik:GridEditCommandColumn>
                                                                                    <telerik:GridBoundColumn DataField="ConTypCode" FilterControlAltText="Filter ConTypCode  column"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Contact Type"
                                                                                        SortExpression="ConTypCode" UniqueName="ConTypCode">
                                                                                        <HeaderStyle Width="30px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="30px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="FIDSSN" FilterControlAltText="Filter FIDSSN  column"
                                                                                        FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                                        HeaderText="SSN" SortExpression="FIDSSN" UniqueName="FIDSSN">
                                                                                        <HeaderStyle Width="40px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="40px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="Name" FilterControlAltText="Filter Name  column"
                                                                                        FilterControlWidth="85%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true"
                                                                                        HeaderText="Name" SortExpression="Name" UniqueName="Name">
                                                                                        <HeaderStyle Width="100px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="100px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="Effective_Date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        HeaderStyle-Width="30px" DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="Effective_Date"
                                                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date" ItemStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="30px" HeaderStyle-HorizontalAlign="Center"
                                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="Termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        HeaderStyle-Width="30px" DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="Termination_date"
                                                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date" ItemStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="30px" HeaderStyle-HorizontalAlign="Center"
                                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridCheckBoxColumn DataField="ShowPortFlg" FilterControlAltText="Filter ShowPortFlg column"
                                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" HeaderText="Portal?"
                                                                                        SortExpression="ShowPortFlg" UniqueName="ShowPortFlg">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="20px" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="20px" />
                                                                                        <FilterTemplate>
                                                                                            <telerik:RadComboBox ID="rcbPortFlg" runat="server" SelectedValue='<%# TryCast(Container, GridItem).OwnerTableView.GetColumn("ShowPortFlg").CurrentFilterValue %>'
                                                                                                OnClientSelectedIndexChanged="rcbPortFlg_OnClientSelectedIndexChanged" Width="100%"
                                                                                                MarkFirstMatch="true" HighlightTemplatedItems="true" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                                                                <Items>
                                                                                                    <telerik:RadComboBoxItem Text="All" Value="All" Selected="true" />
                                                                                                    <telerik:RadComboBoxItem Text="Yes" Value="Y" />
                                                                                                    <telerik:RadComboBoxItem Text="No" Value="N" />
                                                                                                </Items>
                                                                                            </telerik:RadComboBox>
                                                                                            <telerik:RadScriptBlock ID="rsbPortFlg" runat="server">
                                                                                                <script type="text/javascript">
                                                                                                    function rcbPortFlg_OnClientSelectedIndexChanged(sender, args) {
                                                                                                        var tableView = $find("<%# TryCast(Container, GridItem).OwnerTableView.ClientID %>");
                                                                                                        if (args.get_item().get_value() == "All")
                                                                                                            tableView.filter("ShowPortFlg", args.get_item().get_value(), "NoFilter");
                                                                                                        else
                                                                                                            tableView.filter("ShowPortFlg", args.get_item().get_value(), "EqualTo");
                                                                                                    }
                                                                                                </script>
                                                                                            </telerik:RadScriptBlock>
                                                                                        </FilterTemplate>
                                                                                    </telerik:GridCheckBoxColumn>
                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                        UniqueName="DeleteContact">
                                                                                        <HeaderStyle Width="10px" />
                                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="10px" Wrap="true" />
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td>
                                                                        <telerik:RadGrid ID="rgContactsInfo" runat="server" AllowPaging="false" AllowSorting="True"
                                                                            ResolvedRenderMode="Classic" AllowFilteringByColumn="false" AllowAutomaticInserts="true"
                                                                            AllowAutomaticUpdates="true" AllowAutomaticDeletes="true" Width="100%" AutoGenerateColumns="False"
                                                                            CellSpacing="0" GridLines="None">
                                                                            <ValidationSettings ValidationGroup="vgContactsInfo" />
                                                                            <ClientSettings EnablePostBackOnRowClick="false">
                                                                                <Selecting AllowRowSelect="true" />
                                                                                <Scrolling UseStaticHeaders="true" ScrollHeight="150px" AllowScroll="true" />
                                                                                <ClientEvents OnCommand="rgContactsInfo_OnCommand" OnRowDataBound="rgContactsInfo_OnRowDataBound"
                                                                                    OnGridCreated="rgContactsInfo_GridCreated" />
                                                                            </ClientSettings>
                                                                            <MasterTableView EditMode="InPlace" AllowMultiColumnSorting="true" Width="100%" CommandItemDisplay="Top"
                                                                                ClientDataKeyNames="ConConID,ConInfID,ConID">
                                                                                <CommandItemSettings AddNewRecordText="Add Contact Info" RefreshText="" />
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn DataField="InfoTypCode" FilterControlAltText="Filter InfoTypCode  column"
                                                                                        AutoPostBackOnFilter="true" HeaderText="Contact Method" SortExpression="InfoTypCode"
                                                                                        UniqueName="InfoTypCode">
                                                                                        <HeaderStyle Width="150px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="150px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="Info" FilterControlAltText="Filter Info  column"
                                                                                        AutoPostBackOnFilter="true" HeaderText="Info" SortExpression="Info" UniqueName="Info">
                                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="effective_date" FilterControlAltText="Filter effective_date  column"
                                                                                        AutoPostBackOnFilter="true" HeaderText="Eff Date" SortExpression="effective_date"
                                                                                        UniqueName="effective_date">
                                                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="termination_date" FilterControlAltText="Filter termination_date  column"
                                                                                        AutoPostBackOnFilter="true" HeaderText="Term Date" SortExpression="termination_date"
                                                                                        UniqueName="termination_date">
                                                                                        <HeaderStyle Width="120px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="120px" HorizontalAlign="Center" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="Qualifier" FilterControlAltText="Filter Qualifier  column"
                                                                                        AutoPostBackOnFilter="true" HeaderText="Qualifier" SortExpression="Qualifier"
                                                                                        UniqueName="Qualifier">
                                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="Notes" FilterControlAltText="Filter Notes  column"
                                                                                        AutoPostBackOnFilter="true" HeaderText="Notes" SortExpression="Notes" UniqueName="Notes">
                                                                                        <HeaderStyle Width="180px" Font-Bold="true" HorizontalAlign="Center" Wrap="false" />
                                                                                        <ItemStyle Width="180px" HorizontalAlign="Left" VerticalAlign="top" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" Text="Delete"
                                                                                        UniqueName="DeleteContactInfo">
                                                                                        <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="25px" Wrap="false" />
                                                                                        <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Width="25px" Wrap="false" />
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </telerik:RadPageView>
                                                    <telerik:RadPageView ID="rpvAltKeys" runat="server" Width="100%">
                                                        <div id="divGrpAltKeys" runat="server">
                                                            <table id="tblGrpAltKeys" runat="server" width="100%" style="table-layout: fixed"
                                                                cellpadding="0" cellspacing="0">
                                                                <tr>
                                                                    <td>
                                                                        <telerik:RadGrid ID="rgAltKeys" runat="server" AllowSorting="true" Width="100%" AutoGenerateColumns="False"
                                                                            AllowFilteringByColumn="true" GroupPanelPosition="Top">
                                                                            <ClientSettings>
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" FrozenColumnsCount="3" />
                                                                                <Selecting AllowRowSelect="true" />
                                                                                <ClientEvents OnGridCreated="rgAltKeys_OnGridCreated" OnCommand="rgAltKeys_OnCommand"
                                                                                    OnRowDataBound="rgAltKeys_OnRowDataBound" />
                                                                            </ClientSettings>
                                                                            <ValidationSettings ValidationGroup="vgAltKeys" />
                                                                            <MasterTableView AllowMultiColumnSorting="true" CommandItemDisplay="Top">
                                                                                <CommandItemSettings AddNewRecordText="Add Alt Key" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblAltKeyCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td style="width: 20px">
                                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                    OnClientClick=" return lnkAddRcd_OnClientClick(this);" CommandName="InitInsert"
                                                                                                    ToolTip="Add Alt Key" />
                                                                                            </td>
                                                                                            <td style="white-space: nowrap">
                                                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return lnkAddRcd_OnClientClick(this);"
                                                                                                    CommandName="InitInsert" Text="Add Alt Key" SkinID="NoBold"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px">
                                                                                                <asp:LinkButton ID="lnkAltKeyClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    Style="display: none;" OnClientClick="return lnkAltKeyClearFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="width: 63px; white-space: nowrap;">
                                                                                                <asp:LinkButton ID="lnkAltKeyFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkAltKeyFilter_OnClientClick(this);"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgAltRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgAltRefresh_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter AltKeyEditColumn column"
                                                                                        InsertText="Save" UpdateText="Update" UniqueName="AltKeyEditColumn">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                                    </telerik:GridEditCommandColumn>
                                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter name column" FilterControlWidth="80%"
                                                                                        DataType="System.String" UniqueName="name" DataField="name" HeaderText="Alt Key"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" AllowSorting="true">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="300px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn FilterControlAltText="Filter obj_cls_value column" FilterControlWidth="70%"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" DataType="System.String"
                                                                                        UniqueName="obj_cls_value" HeaderText="Value" DataField="obj_cls_value" AllowSorting="true">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="True" Width="200px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="200px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="effective_date" HeaderText="Eff Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        HeaderStyle-Width="120px" DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="effective_date"
                                                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="effective_date" ItemStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="termination_date" HeaderText="Term Date" DataFormatString="{0:MM-dd-yyyy}"
                                                                                        HeaderStyle-Width="120px" DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="75%" SortExpression="termination_date"
                                                                                        FilterDateFormat="MM-dd-yyyy" UniqueName="termination_date" ItemStyle-HorizontalAlign="Center"
                                                                                        ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px" HeaderStyle-HorizontalAlign="Center"
                                                                                        HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridBoundColumn DataField="notes" FilterControlAltText="Filter notes column"
                                                                                        FilterControlWidth="90%" HeaderText="Notes" SortExpression="notes" UniqueName="notes"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="250px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="true" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                                        UniqueName="AltKeyDeletecolumn">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </telerik:RadPageView>
                                                    <telerik:RadPageView ID="rpvCustomerService" runat="server" Width="100%">
                                                        <div id="divGrpCustomerService" runat="server">
                                                            <table id="tblGrpCustomerService" runat="server" width="100%" style="table-layout: fixed"
                                                                cellpadding="0" cellspacing="0">
                                                                <tr>
                                                                    <td>
                                                                        <telerik:RadGrid ID="rgCustomerService" runat="server" AllowSorting="true" GroupPanelPosition="Top"
                                                                            ResolvedRenderMode="Classic" Width="100%" AllowFilteringByColumn="true" PageSize="150">
                                                                            <ClientSettings>
                                                                                <Selecting AllowRowSelect="true" />
                                                                                <Scrolling AllowScroll="true" FrozenColumnsCount="1" UseStaticHeaders="true" />
                                                                                <ClientEvents OnGridCreated="rgCustomerService_OnGridCreated" OnCommand="rgCustomerService_OnCommand"
                                                                                    OnRowDataBound="rgCustomerService_OnRowDataBound" />
                                                                            </ClientSettings>
                                                                            <MasterTableView CommandItemDisplay="Top" AutoGenerateColumns="False" AllowMultiColumnSorting="true">
                                                                                <CommandItemSettings AddNewRecordText="Customer Service" ShowAddNewRecordButton="true"
                                                                                    ShowRefreshButton="true" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblCustServCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td style="white-space: nowrap;">
                                                                                                <asp:Label ID="lblCustServCmdItmTxt" runat="server" Text="Customer Service" SkinID="NoBold"></asp:Label>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                                <asp:LinkButton ID="lnkGrpCustmClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkGrpCustmClearFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                                <asp:LinkButton ID="lnkGrpCustmFilt" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkGrpCustmFilt_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgCustRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgCustRefresh_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn DataField="cst_call_typ_code" FilterControlAltText="Filter cst_call_typ_code column"
                                                                                        HeaderText="Call Type" SortExpression="cst_call_typ_code" UniqueName="cst_call_typ_code"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="120px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="120px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="called_by" FilterControlAltText="Filter called_by column"
                                                                                        HeaderText="Called By" SortExpression="called_by" UniqueName="called_by" CurrentFilterFunction="StartsWith"
                                                                                        AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="contact_info" FilterControlAltText="Filter contact_info column"
                                                                                        HeaderText="Contact Info" SortExpression="contact_info" UniqueName="contact_info"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" FilterControlWidth="75%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="130px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridTemplateColumn DataField="cs_rep_comment" FilterControlAltText="Filter cs_rep_comment column"
                                                                                        HeaderText="CS Comment" SortExpression="cs_rep_comment" UniqueName="cs_rep_comment"
                                                                                        FilterControlWidth="70%" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true">
                                                                                        <ItemTemplate>
                                                                                            <asp:LinkButton ID="lnkCSComment" runat="server" Width="20px" ForeColor="Blue" OnClientClick="return lnkGrpCSComment_OnClientClick(this);">
                                                                                            </asp:LinkButton>
                                                                                            <asp:Label ID="lblCSComment" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                                                                        </ItemTemplate>
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Wrap="false"
                                                                                            Width="190px" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="190px" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="call_time" HeaderText="Call Time" HeaderStyle-Width="155px"
                                                                                        DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy"
                                                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="75px" SortExpression="call_time"
                                                                                        UniqueName="call_time" ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top"
                                                                                        ItemStyle-Width="155px" HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top"
                                                                                        HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridBoundColumn DataField="cst_source" FilterControlAltText="Filter cst_source column"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Source"
                                                                                        SortExpression="cst_source" UniqueName="cst_source" FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="cst_status" FilterControlAltText="Filter cst_status column"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Status"
                                                                                        SortExpression="cst_status" UniqueName="cst_status" FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="cs_username" FilterControlAltText="Filter cs_username column"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="CS Rep"
                                                                                        SortExpression="cs_username" UniqueName="cs_username" FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn DataField="resolved_username" FilterControlAltText="Filter resolved_username column"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Resolver"
                                                                                        SortExpression="resolved_username" UniqueName="resolved_username" FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="100px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="100px" Wrap="false" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridDateTimeColumn DataField="resolved_date" HeaderText="Res. Date" HeaderStyle-Width="120px"
                                                                                        DataType="System.DateTime" PickerType="None" AutoPostBackOnFilter="true" FilterDateFormat="MM-dd-yyyy"
                                                                                        FilterControlAltText="Filter resolved_date column" CurrentFilterFunction="EqualTo"
                                                                                        FilterControlWidth="75px" SortExpression="resolved_date" UniqueName="resolved_date"
                                                                                        ItemStyle-HorizontalAlign="Center" ItemStyle-VerticalAlign="Top" ItemStyle-Width="120px"
                                                                                        HeaderStyle-HorizontalAlign="Center" HeaderStyle-VerticalAlign="Top" HeaderStyle-Font-Bold="true">
                                                                                    </telerik:GridDateTimeColumn>
                                                                                    <telerik:GridBoundColumn DataField="resolver_comment" FilterControlAltText="Filter resolver_comment column"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" HeaderText="Resolver Comment"
                                                                                        SortExpression="resolver_comment" UniqueName="resolver_comment" FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="260px"
                                                                                            Wrap="false" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="260px" />
                                                                                    </telerik:GridBoundColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </telerik:RadPageView>
                                                    <telerik:RadPageView ID="rpvProvidedServices" runat="server" Width="100%">
                                                        <div id="divProvidedServices" runat="server">
                                                            <table id="tblProvidedServices" runat="server" width="100%" style="table-layout: fixed"
                                                                cellpadding="0" cellspacing="0">
                                                                <tr>
                                                                    <td>
                                                                        <telerik:RadGrid ID="rgGrpProvService" runat="server" AllowAutomaticDeletes="True"
                                                                            PageSize="100" AllowAutomaticInserts="True" AllowAutomaticUpdates="True" GroupPanelPosition="Top"
                                                                            ResolvedRenderMode="Classic" Width="100%" AllowFilteringByColumn="true" AllowSorting="true">
                                                                            <ClientSettings>
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                <ClientEvents OnCommand="rgGrpProvService_OnCommand" OnRowDataBound="rgGrpProvService_OnRowDataBound"
                                                                                    OnBatchEditCellValueChanged="rgGrpProvService_OnBatchEditCellValueChanged" OnGridCreated="rgGrpProvService_OnGridCreated" />
                                                                                <Selecting AllowRowSelect="true" />
                                                                            </ClientSettings>
                                                                            <ValidationSettings ValidationGroup="vgGrpProvservice" />
                                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" EditMode="Batch"
                                                                                AllowMultiColumnSorting="true" AllowAutomaticDeletes="true" BatchEditingSettings-OpenEditingEvent="Click"
                                                                                ClientDataKeyNames="grp_adm_serv_id,adm_serv_id,memo,effective_date,termination_date"
                                                                                BatchEditingSettings-EditType="Row" AllowAutomaticInserts="true" AllowAutomaticUpdates="true">
                                                                                <CommandItemSettings AddNewRecordText="Add Provided Service" />
                                                                                <CommandItemTemplate>
                                                                                    <table width="100%">
                                                                                        <tr>
                                                                                            <td style="width: 140px" valign="top">
                                                                                                <asp:ImageButton ID="ibAddNewRecord" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                    ToolTip="Add Provider Service" Style="vertical-align: top;" CommandName="InitInsert"
                                                                                                    OnClientClick=" return lnkAddProvServ_OnClientClick(this);" />
                                                                                                <asp:LinkButton ID="InitInsertButton" runat="server" Text="Add Provided Service"
                                                                                                    OnClientClick=" return lnkAddProvServ_OnClientClick(this);" CommandName="InitInsert"
                                                                                                    Style="vertical-align: top"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td style="width: 100px" valign="top">
                                                                                                <asp:ImageButton ID="ibSaveChanges" runat="server" Style="vertical-align: top" ImageUrl="~/Picture/Update.gif"
                                                                                                    OnClientClick="return ibProvServiceSaveChanges_OnClientClick(this);" ToolTip="Save Changes" />
                                                                                                <asp:LinkButton ID="lbSaveChanges" runat="server" Text="Save changes" Style="vertical-align: top"
                                                                                                    OnClientClick="return ibProvServiceSaveChanges_OnClientClick(this);"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td valign="top">
                                                                                                <asp:ImageButton ID="ibProvCancelChanges" runat="server" ImageUrl="~/Picture/Cancel.gif"
                                                                                                    OnClientClick="return lbProvCancelChanges_OnClientClick(this);" ToolTip="Cancel Changes" />
                                                                                                <asp:LinkButton ID="lbProvCancelChanges" runat="server" Text="Cancel changes" Style="vertical-align: top"
                                                                                                    OnClientClick="return lbProvCancelChanges_OnClientClick(this);"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td style="width: 70px; white-space: nowrap;" align="right" valign="top">
                                                                                                <asp:LinkButton ID="lnkProvServClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkProvServClearFilter_OnClientClick(this);"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="width: 63px; white-space: nowrap;" valign="top">
                                                                                                <asp:LinkButton ID="lnkRptFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkRptFilter_OnClientClick(this);"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;" valign="top">
                                                                                                <asp:ImageButton ID="imgProvServRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgProvServRefresh_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridTemplateColumn DataField="adm_serv_code" FilterControlAltText="Filter adm_serv_code column"
                                                                                        HeaderText="Service" UniqueName="adm_serv_code" AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith"
                                                                                        SortExpression="adm_serv_code" FilterControlWidth="80%">
                                                                                        <InsertItemTemplate>
                                                                                            <telerik:RadComboBox ID="rcbAdminServices" runat="server" MarkFirstMatch="true" DropDownWidth="550px"
                                                                                                EmptyMessage="Select" HighlightTemplatedItems="true" Width="140px" Filter="StartsWith"
                                                                                                OnClientSelectedIndexChanged="rcbAdminServices_OnClientSelectedIndexChanged"
                                                                                                OnClientItemsRequesting="rcbAdminServices_OnClientItemsRequesting" OnClientItemsRequested="rcbAdminServices_OnClientItemsRequested"
                                                                                                EnableLoadOnDemand="true" DataTextField="adm_serv_code" DataValueField="adm_serv_id"
                                                                                                TabIndex="1">
                                                                                                <HeaderTemplate>
                                                                                                    <table width="450px">
                                                                                                        <tr>
                                                                                                            <td align="left" style="width: 100px;">
                                                                                                                <asp:Label ID="lblAdmServCodeHdr" runat="server" Text="Code"></asp:Label>
                                                                                                            </td>
                                                                                                            <td align="left" style="width: 350px;">
                                                                                                                <asp:Label ID="lblAdmServDescHdr" runat="server" Text="Description">
                                                                                                                </asp:Label>
                                                                                                            </td>
                                                                                                        </tr>
                                                                                                    </table>
                                                                                                </HeaderTemplate>
                                                                                                <ClientItemTemplate>
                                                                           <table width="450px">
                                                                            <tr>
                                                                                <td align="left" style="width: 100px;">
                                                                                   #= Text #
                                                                                </td>
                                                                                <td align="left" style="width: 350px;">
                                                                                 #= Attributes.description #   
                                                                                    </asp:Label>
                                                                                </td>
                                                                            </tr>
                                                                        </table>
                                                                                                </ClientItemTemplate>
                                                                                                <WebServiceSettings Method="GetAdminServ" Path="SetupGroups.aspx">
                                                                                                </WebServiceSettings>
                                                                                            </telerik:RadComboBox>
                                                                                            <asp:Label ID="lblAdmServCode" runat="server" Text="*" SkinID="clserror"></asp:Label>
                                                                                            <asp:RequiredFieldValidator ID="rfvAdmServCode" runat="server" Display="Dynamic"
                                                                                                ControlToValidate="rcbAdminServices" ErrorMessage="<br />Please select Service"
                                                                                                ForeColor="Red" ValidationGroup="vgGrpProvservice"></asp:RequiredFieldValidator>
                                                                                        </InsertItemTemplate>
                                                                                        <EditItemTemplate>
                                                                                        </EditItemTemplate>
                                                                                        <ClientItemTemplate>
                                                            #= adm_serv_code # 
                                                                                        </ClientItemTemplate>
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="190px" />
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="190px" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridTemplateColumn DataField="adm_serv_id" FilterControlAltText="Filter adm_serv_id column"
                                                                                        HeaderText="" SortExpression="adm_serv_id" UniqueName="adm_serv_id">
                                                                                        <InsertItemTemplate>
                                                                                            <asp:HiddenField ID="hfAdmServID" runat="server" />
                                                                                        </InsertItemTemplate>
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="0px" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridTemplateColumn HeaderText="Service Description" FilterControlAltText="Filter description column"
                                                                                        DataField="description" UniqueName="description" FilterControlWidth="88%" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="StartsWith" SortExpression="description">
                                                                                        <ClientItemTemplate>
                                                              #= description # 
                                                                                        </ClientItemTemplate>
                                                                                        <EditItemTemplate>
                                                                                        </EditItemTemplate>
                                                                                        <InsertItemTemplate>
                                                                                            <telerik:RadTextBox ID="rtbAdmDes" runat="server" ReadOnly="true" Width="95%">
                                                                                            </telerik:RadTextBox>
                                                                                        </InsertItemTemplate>
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridTemplateColumn DataField="effective_date" DataType="System.DateTime"
                                                                                        FilterControlAltText="Filter effective_date column" HeaderText="Eff Date" SortExpression="effective_date"
                                                                                        UniqueName="effective_date" AutoPostBackOnFilter="true" CurrentFilterFunction="EqualTo"
                                                                                        FilterControlWidth="75%">
                                                                                        <EditItemTemplate>
                                                                                            <telerik:RadDatePicker ID="rdpServEffDate" runat="server" Width="100px" MinDate="01-01-1900"
                                                                                                MaxDate="01-01-3000" DateInput-DateFormat="MM-dd-yyyy">
                                                                                                <DateInput ID="diSerEffDate" runat="server" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                            <asp:Label ID="lblManEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                                                            <br />
                                                                                            <asp:RequiredFieldValidator ID="rfvServEffDate" runat="server" ControlToValidate="rdpServEffDate"
                                                                                                ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgGrpProvservice"
                                                                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                                                                        </EditItemTemplate>
                                                                                        <ClientItemTemplate>
                                                              #= effective_date # 
                                                                                        </ClientItemTemplate>
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" Width="150px" />
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridTemplateColumn DataField="termination_date" DataType="System.DateTime"
                                                                                        FilterControlAltText="Filter termination_date column" HeaderText="Term Date"
                                                                                        SortExpression="termination_date" UniqueName="termination_date" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="EqualTo" FilterControlWidth="75%">
                                                                                        <EditItemTemplate>
                                                                                            <telerik:RadDatePicker ID="rdpServTermDate" runat="server" Width="100px" MinDate="01/01/1900"
                                                                                                MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                                                                <DateInput ID="diServTerm" runat="server" TabIndex="3" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                                                                </DateInput>
                                                                                            </telerik:RadDatePicker>
                                                                                        </EditItemTemplate>
                                                                                        <ClientItemTemplate>
                                                              #= termination_date # 
                                                                                        </ClientItemTemplate>
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" />
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="150px" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridTemplateColumn DataField="memo" FilterControlAltText="Filter memo column"
                                                                                        HeaderText="Comments" SortExpression="memo" UniqueName="MEMO" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="90%">
                                                                                        <EditItemTemplate>
                                                                                            <telerik:RadTextBox ID="rtbServiceMemo" runat="server" Width="300px" MaxLength="80"
                                                                                                TabIndex="4" ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-transform: uppercase">
                                                                                            </telerik:RadTextBox>
                                                                                        </EditItemTemplate>
                                                                                        <ClientItemTemplate>
                                                               #= memo # 
                                                                                        </ClientItemTemplate>
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="300px" />
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="300px" />
                                                                                    </telerik:GridTemplateColumn>
                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter column column"
                                                                                        UniqueName="GrpProvServDelClmn">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                        <telerik:RadListBox ID="rlbProvServices" runat="server" Style="display: none;">
                                                                        </telerik:RadListBox>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </telerik:RadPageView>
                                                    <telerik:RadPageView ID="rpvPortalLinks" runat="server" Width="100%">
                                                        <div id="divPortalLinks" runat="server">
                                                            <table id="tblGrpPortalLinks" runat="server" width="100%" style="table-layout: fixed"
                                                                cellpadding="0" cellspacing="0">
                                                                <tr>
                                                                    <td>
                                                                        <telerik:RadGrid ID="rgGrpPortalLink" runat="server" Width="100%" AllowFilteringByColumn="true"
                                                                            GroupingSettings-CaseSensitive="false" AllowSorting="true">
                                                                            <ClientSettings>
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                <ClientEvents OnGridCreated="rgGrpPortalLink_GridCreated" OnCommand="rgGrpPortalLink_OnCommand"
                                                                                    OnRowDataBound="rgGrpPortalLink_OnRowDataBound" />
                                                                                <Selecting AllowRowSelect="true" />
                                                                            </ClientSettings>
                                                                            <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                                EditMode="InPlace">
                                                                                <CommandItemSettings AddNewRecordText="Add Portal Link" />
                                                                                <CommandItemTemplate>
                                                                                    <table id="tblPortLnkCmItmTmplte" runat="server" width="100%">
                                                                                        <tr>
                                                                                            <td style="width: 20px">
                                                                                                <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                    ToolTip="Add Portal Link" OnClientClick=" return imgAddRecordPort_OnClientClick(this);"
                                                                                                    CommandName="InitInsert" />
                                                                                            </td>
                                                                                            <td style="white-space: nowrap;">
                                                                                                <asp:LinkButton ID="lnkAddBtn" runat="server" OnClientClick="return imgAddRecordPort_OnClientClick(this);"
                                                                                                    Text="Add Portal Link" SkinID="NoBold"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                                <asp:LinkButton ID="lnkPrtClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter"
                                                                                                    OnClientClick="return lnkPrtClearFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 63px;">
                                                                                                <asp:LinkButton ID="lnkPortLnkFilter" runat="server" Text="Hide Filter" CommandName="ShowFilter"
                                                                                                    OnClientClick="return lnkPortLnkFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" width="20px" style="white-space: nowrap;">
                                                                                                <asp:ImageButton ID="imgPortRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" OnClientClick="return imgPortRefresh_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                                                        CancelText="Cancel" UniqueName="GrpPortalEditCmdColumn" HeaderStyle-Width="50px">
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="false" />
                                                                                    </telerik:GridEditCommandColumn>
                                                                                    <telerik:GridBoundColumn DataField="website" FilterControlAltText="Filter website column"
                                                                                        HeaderText="Actual Url Link" SortExpression="website" UniqueName="website" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="95%">
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                                    </telerik:GridBoundColumn>
                                                                                   <%-- adding Display Links Column Begin--%>
                                                                                     <telerik:GridBoundColumn DataField="display_link_desc" FilterControlAltText="Filter display_link_desc column"
                                                                                        HeaderText="Display Link As" SortExpression="display_link_desc" UniqueName="display_link_desc" AutoPostBackOnFilter="true"
                                                                                        CurrentFilterFunction="StartsWith" FilterControlWidth="95%">
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" />
                                                                                    </telerik:GridBoundColumn>
                                                                                      <%-- adding Display Links Column End--%>
                                                                                    <telerik:GridBoundColumn DataField="description" FilterControlAltText="Filter description column"
                                                                                        HeaderText="Description" SortExpression="description" UniqueName="description"
                                                                                        AutoPostBackOnFilter="true" CurrentFilterFunction="StartsWith" FilterControlWidth="95%">
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="true" />
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" FilterControlAltText="Filter GridPortLnkDelClmn column"
                                                                                        UniqueName="GridPortLnkDelClmn">
                                                                                        <HeaderStyle Font-Bold="True" HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </telerik:RadPageView>
                                                    <telerik:RadPageView ID="rpvDoceboUsers" runat="server" Width="100%">
                                                        <div id="divDocebouser" runat="server">
                                                            <table id="tblDocebouser" runat="server" style="table-layout: fixed">
                                                                <tr>
                                                                    <td style="padding-left: 10px; white-space: nowrap; width: 350px">
                                                                        <asp:Label ID="lblDoceboBranchCode" runat="server" Text="Docebo Branch Code:"></asp:Label>
                                                                        <asp:Label ID="lblBindDoceboBranchCode" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                                    </td>
                                                                    <td>
                                                                        <asp:Label ID="lblLastAPIDate" runat="server" Text="Last API Date:"></asp:Label>
                                                                        <asp:Label ID="lblLastAPICallDate" runat="server" Text="" SkinID="NoBold"></asp:Label>                                                                        
                                                                    </td>
                                                                    <td align="right">
                                                                        <telerik:RadButton ID="rbCreateEmployees" runat="server" Text="Create Users for Employee(s)" AutoPostBack="false"
                                                                            OnClientClicked="rbCreateEmployees_OnClientClicked">
                                                                        </telerik:RadButton>
                                                                        <telerik:RadButton ID="rbSyncRefresh" runat="server" Text="Refresh for Sync Status" AutoPostBack="false"
                                                                            OnClientClicked="rbSyncRefresh_OnClientClicked">
                                                                        </telerik:RadButton>
                                                                    </td>
                                                                </tr>
                                                                <tr>
                                                                    <td align="left">
                                                                        <telerik:RadButton ID="rbCreateClient" runat="server" Text="Create Client" AutoPostBack="false"
                                                                            OnClientClicked="rbCreateClient_OnClientClicked">
                                                                        </telerik:RadButton>
                                                                    </td>
                                                                    <td></td>
                                                                    <td align="right">
                                                                        <asp:Label ID="lblLastSyncDate" runat="server" Text="Last Synchronized Date: "></asp:Label>
                                                                        <asp:Label ID="lblLastSyncDateVal" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                                                    </td>                                                                    
                                                                </tr>
                                                                <tr>
                                                                    <td colspan="3">
                                                                        <telerik:RadGrid ID="rgSetupDoceboUser" runat="server"
                                                                            AllowMultiColumnSorting="true" GridLines="None" AutoGenerateColumns="false"
                                                                            GroupPanelPosition="Top" ResolvedRenderMode="Classic" AllowFilteringByColumn="true"
                                                                            Width="100%" AllowSorting="true" PageSize="10" AllowPaging="true">
                                                                            <PagerStyle AlwaysVisible="true" />
                                                                            <ClientSettings Selecting-AllowRowSelect="true">
                                                                                <Scrolling AllowScroll="true" UseStaticHeaders="true" />
                                                                                <ClientEvents OnGridCreated="rgSetupDoceboUser_OnGridCreated" OnCommand="rgSetupDoceboUser_OnCommand" />
                                                                            </ClientSettings>
                                                                            <MasterTableView AutoGenerateColumns="false" CommandItemDisplay="Top" AllowMultiColumnSorting="true"
                                                                                ClientDataKeyNames="port_user_id,username,docebo_user_name,last_api_date,description,doc_usr_inf_id,rep_loc_id,location"
                                                                                TableLayout="Fixed">
                                                                                <NoRecordsTemplate>
                                                                                    <center>
                                                                                        No Records to Display
                                                                                    </center>
                                                                                </NoRecordsTemplate>
                                                                                <CommandItemTemplate>
                                                                                    <table width="100%" runat="server">
                                                                                        <tr>
                                                                                            <td style="width: 1px">
                                                                                                <asp:ImageButton ID="ibAddDoceboPowerUser" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                                                                    ToolTip="Add Docebo Power User" OnClientClick="return ibAddDoceboPowerUser(this)" />
                                                                                            </td>
                                                                                            <td style="white-space: nowrap">
                                                                                                <asp:LinkButton ID="lbAddNewRecordsSetupDoceboUser" runat="server"
                                                                                                    Text="Add Docebo Power User" ToolTip="Add Docebo Power User" SkinID="NoBold" OnClientClick="return ibAddDoceboPowerUser(this)"></asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 10px;">
                                                                                                <asp:LinkButton ID="lnkClearFilter" runat="server" Text="Clear Filter" OnClientClick="return lnkClearFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 70px;">
                                                                                                <asp:LinkButton ID="lnkDoceboFilter" runat="server" Text="Hide Filter" OnClientClick="return lnkDoceboFilter_OnClientClick(this);">
                                                                                                </asp:LinkButton>
                                                                                            </td>
                                                                                            <td align="right" style="white-space: nowrap; width: 20px;">
                                                                                                <asp:ImageButton ID="imgDoceboRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                                                                    Width="18px" Height="18px" ToolTip="Refresh" OnClientClick="return imgDoceboRefresh_OnClientClick(this);" />
                                                                                            </td>
                                                                                        </tr>
                                                                                    </table>
                                                                                </CommandItemTemplate>
                                                                                <Columns>
                                                                                    <telerik:GridBoundColumn HeaderText="Portal Username" DataField="username" UniqueName="username"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="username"
                                                                                        FilterControlAltText="Filter username column" FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" Font-Bold="true" VerticalAlign="Top" Width="25%" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="Docebo Username" DataField="docebo_user_name" UniqueName="docebo_user_name"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="docebo_user_name"
                                                                                        FilterControlAltText="Filter docebo_user_name column"
                                                                                        FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="25%" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="Location" DataField="location" UniqueName="location"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="location"
                                                                                        FilterControlAltText="Filter location column"
                                                                                        FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="25%" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="Docebo Branch Code" DataField="docebo_branch_code" UniqueName="docebo_branch_code"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="docebo_branch_code"
                                                                                        FilterControlAltText="Filter docebo_branch_code column"
                                                                                        FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="25%" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="Location Description" DataField="description" UniqueName="description"
                                                                                        CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="true" SortExpression="description"
                                                                                        FilterControlAltText="Filter description column"
                                                                                        FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="25%" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                                                                    </telerik:GridBoundColumn>
                                                                                    <telerik:GridBoundColumn HeaderText="Last API Date" DataField="last_api_date" UniqueName="last_api_date"
                                                                                         SortExpression="last_api_date"
                                                                                         AllowFiltering="false"
                                                                                        FilterControlWidth="70%">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Font-Bold="true" Width="25%" />
                                                                                        <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="false" Width="25%" />
                                                                                    </telerik:GridBoundColumn>
                                                                                      <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" UniqueName="DoceboDeleteColumn">
                                                                                        <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                                        <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="5%" />
                                                                                    </telerik:GridButtonColumn>
                                                                                </Columns>
                                                                            </MasterTableView>
                                                                        </telerik:RadGrid>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </div>
                                                    </telerik:RadPageView>
                                                </telerik:RadMultiPage>
                                            </td>
                                        </tr>
                                    </table>
                                </td>
                                <%--<td style="width: 9%" valign="top">
                                <table>
                                    <tr>
                                        <td style="padding-top: 1px;" align="right" valign="top">
                                            <telerik:RadTextBox ID="rtbWarn" runat="server" Text="WARN NOTES" Display="false"
                                                Style="text-align: center;" Width="100px" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                ReadOnly="true" BackColor="LightPink" onkeydown="PreventBackSpaceTemp(this, event);">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                </table>
                            </td>--%>
                            </tr>
                        </table>
                    </td>
                </tr>
            </table>
            <table id="tblRepLocWind" runat="server" width="100%" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwRepLocation" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="650px" Height="320px" OnClientClose="rwRepLocation_OnClientClose">
                            <ContentTemplate>
                                <table width="100%">
                                    <tr>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocation" runat="server" Text="Location:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbRepLocation" runat="server" TabIndex="1" Style="text-transform: uppercase"
                                                MaxLength="10" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManLocation" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvLocation" runat="server" ControlToValidate="rtbRepLocation"
                                                Display="Dynamic" ErrorMessage="Please enter Location" ForeColor="Red" ValidationGroup="vgReportLocation"></asp:RequiredFieldValidator>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocDescription" runat="server" Text="Description:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadTextBox ID="rtbRepLocDescription" runat="server" TabIndex="2" Style="text-transform: uppercase"
                                                MaxLength="60" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblManRepLocDescription" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvRepLocDescription" runat="server" ControlToValidate="rtbRepLocDescription"
                                                Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgReportLocation"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocBill" runat="server" Text="Bill?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbRepLocBill" runat="server" TabIndex="3" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocBranchOf" runat="server" Text="Branch of:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbRepLocBranchOf" runat="server" MarkFirstMatch="true"
                                                Filter="StartsWith" TabIndex="4" Width="60%" EmptyMessage="Select" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="rep_loc_id"
                                                DataTextField="rep_loc_code" OnClientItemsRequested="rcbRepLocBranchOf_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbRepLocBranchOf_OnClientItemsRequesting" DropDownWidth="200px"
                                                EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbRepLocBranchOf_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbRepLocBranchOf_OnClientDropDownClosed">
                                                <WebServiceSettings Path="SetupGroups.aspx" Method="GetRepLocBranchOf">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblRepLocBranchof" runat="server" Text="Location">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:HiddenField ID="hfRepLocBranchOf" runat="server" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top" style="padding-left: 2px">
                                            <asp:Label ID="lblCensusByDept" runat="server" Text="Census By Dept?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbCensusByDept" runat="server" TabIndex="5" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                         <td align="left" valign="top" style="padding-left: 2px">
                                            <asp:Label ID="lblRtebrk" runat="server" Text="Rte Brk?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbRepLocRteBrk" runat="server" TabIndex="5" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                    </tr>
                                    <tr>
                                       
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblCenBrk" runat="server" Text="Cen Brk?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbRepLocCenBrk" runat="server" TabIndex="6" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblDeptSum" runat="server" Text="Dept Sum?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbRepLocDeptSum" runat="server" TabIndex="7" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblShowAdj" runat="server" Text="Show Adj?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbRepLocShowAdj" runat="server" TabIndex="8" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                        <td align="left" valign="top" style="white-space: nowrap">
                                            <asp:Label ID="lblRepLocInterfacePtyNum" runat="server" Text="Interface Pty Num:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top" style="white-space: nowrap">
                                            <telerik:RadTextBox ID="rtbRepLocInterfacePtyNum" runat="server" ClientEvents-OnBlur="rtbRepLocInterfacePtyNum_OnBlur"
                                                ClientEvents-OnValueChanging="rtbRepLocInterfacePtyNum_OnValueChanging" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                TabIndex="9" MaxLength="40" Width="80%" Style="text-transform: uppercase">
                                            </telerik:RadTextBox>
                                            <%--<asp:Label ID="lblRepLocInterfacePtyNumMan" runat="server" ForeColor="Red" Text="*"></asp:Label>--%>
                                           <%-- <br />
                                            <asp:RequiredFieldValidator ID="rfvRepLocInterfacePtyNum" runat="server" ControlToValidate="rtbRepLocInterfacePtyNum"
                                                Display="Dynamic" ErrorMessage="Please enter Interface Pty Num" ForeColor="Red" ValidationGroup="vgReportLocation"></asp:RequiredFieldValidator>--%>
                                        </td>
                                    </tr>
                                    <tr>
                                        
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblCobra" runat="server" Text="COBRA?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbRepLocCobra" runat="server" Onclick="return cbRepLocCobra_Onclick(this);"
                                                onkeydown="return CheckBox_OnKeyDown(this, event);" TabIndex="10" />
                                        </td>
                                          <td align="left" valign="top">
                                            <asp:Label ID="lblPortal" runat="server" Text="Portal?:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:CheckBox ID="cbRepLocViewInPortal" runat="server" TabIndex="11" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                    </tr>
                                    <tr>
                                      
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocBalanceFwdDt" runat="server" Text="Balance Fwd Dt:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadDatePicker ID="rdpRepLocBalanceFwdDt" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy" DateInput-TabIndex="12"
                                                DateInput-ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadDatePicker>
                                        </td>
                                          <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocBalFwdAdjAmt" runat="server" Text="Bal Fwd Adj Amt:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbRepLocBalFwdAdjAmt" runat="server" TabIndex="13"
                                                Style="text-align: right" MaxLength="10" Width="80%" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                      
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocBalFwdEndDay" runat="server" Text="Bal Fwd End Day:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadNumericTextBox ID="rntbRepLocBalFwdEndDay" runat="server" TabIndex="14"
                                                NumberFormat-DecimalDigits="0" Style="text-align: right" MaxLength="38" Width="50%"
                                                ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadNumericTextBox>
                                        </td>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblRepLocBillLocation" runat="server" Text="Bill Location:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbRepLocBillLocation" runat="server" MarkFirstMatch="true"
                                                Filter="StartsWith" TabIndex="15" Width="160px" EmptyMessage="Select" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="rep_loc_id"
                                                DataTextField="rep_loc_code" OnClientItemsRequested="rcbRepLocBranchOf_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbRepLocBillLocation_OnClientItemsRequesting" DropDownWidth="200px"
                                                EnableLoadOnDemand="true" OnClientSelectedIndexChanged="rcbRepLocBillLocation_OnClientSelectedIndexChanged"
                                                OnClientDropDownClosed="rcbRepLocBillLocation_OnClientDropDownClosed">
                                                <WebServiceSettings Path="SetupGroups.aspx" Method="GetRepLocBranchOf">
                                                </WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                                <asp:Label ID="lblBillRepLoc" runat="server" Text="Location">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:HiddenField ID="hfRepLocBillLocation" runat="server" />
                                        </td>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td align="left" valign="top">
                                            <asp:Label ID="lblCompanyName" runat="server" Text="Company Name:"></asp:Label>
                                        </td>
                                        <td align="left" valign="top">
                                            <telerik:RadComboBox ID="rcbCompanyName" runat="server" MarkFirstMatch="true" DropDownWidth="200px" DataValueField="adh_inv_comp_id"
                                                DataTextField="company_name" Filter="StartsWith" TabIndex="16" Width="160px" EmptyMessage="Select" EnableLoadOnDemand="true"
                                                OnClientKeyPressing="rcb_OnClientKeyPressing" HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true"
                                                OnClientItemsRequested="rcbRepLocBranchOf_OnClientItemsRequested" OnClientItemsRequesting="rcbCompanyName_OnClientItemsRequesting"
                                                OnClientDropDownClosed="rcbCompanyName_OnClientDropDownClosed" OnClientSelectedIndexChanged="rcbCompanyName_OnClientSelectedIndexChanged">
                                                <WebServiceSettings Path="../wsAdhocInvoice.asmx" Method="AdhocCompany"></WebServiceSettings>
                                                <HeaderTemplate>
                                                    <table>
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                                <asp:Label ID="lblCompany" runat="server" Text="Company">
                                                                </asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 100px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:HiddenField ID="hfCompanyId" runat="server" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" align="center" valign="top">
                                            <telerik:RadButton ID="rtbReplocSave" runat="server" Text="Save" TabIndex="16" ValidationGroup="vgReportLocation"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rtbReplocSave_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rtbReplocCancel" runat="server" TabIndex="17" Text="Cancel"
                                                Width="100px" OnClientClicked="rtbReplocCancel_OnClientClicked" AutoPostBack="false"
                                                CausesValidation="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblGroupDtls" runat="server" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwGroups" runat="server" Width="600px" Behaviors="Move,Close"
                            Modal="true" Height="250px" VisibleStatusbar="false" Title="Add Group">
                            <ContentTemplate>
                                <table id="tblGrpDtls" runat="server" width="100%">
                                    <tr>
                                        <td align="center">
                                            <table>
                                                <tr>
                                                    <td valign="top" style="width: 15%;">
                                                        <asp:Label ID="lblSetGrpNum" runat="server" Text="Group Num: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbGroupNum" runat="server" MaxLength="10" Style="text-transform: uppercase"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="130px" TabIndex="1">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblrfGrpNum" runat="server" Text="*" ForeColor="Red">
                                                        </asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvSetGroupNum" runat="server" ControlToValidate="rtbGroupNum"
                                                            ForeColor="Red" Display="Dynamic" ErrorMessage="</br>Please enter Group Num"
                                                            ValidationGroup="vgGroup"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSetGrpName" runat="server" Text="Name:"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbGroupName" runat="server" MaxLength="40" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="2" Width="200px" Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblImpGrpName" runat="server" Text="*" ForeColor="Red">
                                                        </asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvGroupName" runat="server" ControlToValidate="rtbGroupName"
                                                            ForeColor="Red" Display="Dynamic" ErrorMessage=" </br>Please enter Name" ValidationGroup="vgGroup"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 15%;">
                                                        <asp:Label ID="lblSetCobraAdmin" runat="server" Text="Cobra Admin: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadComboBox ID="rcbCobraAdmin" runat="server" Width="160px" MarkFirstMatch="true"
                                                            TabIndex="3" Filter="StartsWith">
                                                            <Items>
                                                                <telerik:RadComboBoxItem Text="No COBRA election" Value="N" Selected="true" />
                                                                <telerik:RadComboBoxItem Text="Group Administered COBRA" Value="G" />
                                                                <telerik:RadComboBoxItem Text="TPA Administered COBRA" Value="T" />
                                                                <telerik:RadComboBoxItem Text="Outsourced COBRA" Value="O" />
                                                            </Items>
                                                        </telerik:RadComboBox>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSetTaxId" runat="server" Text="Tax ID: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbGroupTaxId" runat="server" MaxLength="12" Style="text-transform: uppercase"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="100px" TabIndex="4">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblImpTaxId" runat="server" Text="*" ForeColor="Red">
                                                        </asp:Label>
                                                        <asp:RequiredFieldValidator ID="rfvTaxId" runat="server" ControlToValidate="rtbGroupTaxId"
                                                            ForeColor="Red" Display="Dynamic" ErrorMessage=" </br>Please enter Tax ID" ValidationGroup="vgGroup"></asp:RequiredFieldValidator>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 10%;">
                                                        <asp:Label ID="lblSetSchool" runat="server" Text="School?"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="chInsSchoolFlag" runat="server" TabIndex="5" Onclick="return chInsSchoolFlag_Onclick(this); "
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblSetK12" runat="server" Text="K-12?"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="chInsK12Flag" runat="server" TabIndex="6" Onclick="return chInsK12Flag_Onclick(this);"
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 10%;">
                                                        <asp:Label ID="lblSetKCorporate" runat="server" Text="Corporate?"></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <asp:CheckBox ID="chInsCorpFlag" runat="server" TabIndex="7" Onclick="return chInsCorpFlag_Onclick(this);"
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                    </td>
                                                    <td valign="top">
                                                        <asp:Label ID="lblMPICCode" runat="server" Text="MPI C Code: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMPICCode" runat="server" MaxLength="30" Style="text-transform: uppercase"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="200px" TabIndex="8">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td valign="top" style="width: 15%;">
                                                        <asp:Label ID="lblMBIGrpNum" runat="server" Text="MBI Grp Num: "></asp:Label>
                                                    </td>
                                                    <td valign="top">
                                                        <telerik:RadTextBox ID="rtbMBIGrpnum" runat="server" MaxLength="12" Style="text-transform: uppercase"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" Width="100px" TabIndex="9">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                                <tr>
                                                    <td style="width: 5%; white-space: nowrap; vertical-align: top; padding-top: 5px"
                                                        colspan="4" align="center">
                                                        <telerik:RadButton ID="rbGrpSave" runat="server" Text="Save" OnClientClicked="ibSave_OnClientClick"
                                                            Width="100px" AutoPostBack="false" TabIndex="10" ValidationGroup="vgGroup">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbGrpCancel" runat="server" Text="Cancel" TabIndex="11" AutoPostBack="false"
                                                            Width="100px" OnClientClicked="ibCancel_OnClientClick">
                                                        </telerik:RadButton>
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
            </table>
            <table id="tblGrpAdd" runat="server" width="100%" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwAddress" runat="server" Modal="true" VisibleStatusbar="false"
                            CenterIfModal="true" Title="Add Address" Behaviors="Resize,move,Close" Width="800px"
                            Height="220px" KeepInScreenBounds="true">
                            <ContentTemplate>
                                <table width="100%" style="table-layout: fixed;">
                                    <tr>
                                        <td>
                                            <table width="723px" style="table-layout: fixed;">
                                                <tr>
                                                    <td style="width: 80px" valign="top" nowrap="nowrap">
                                                        <asp:Label ID="lblAddressType" runat="server" Text="Address Type"></asp:Label>
                                                    </td>
                                                    <td style="width: 140px" valign="top">
                                                        <telerik:RadComboBox ID="rcbAddTypeCode" runat="server" OnClientKeyPressing="rcb_OnClientKeyPressing"
                                                            MarkFirstMatch="true" EmptyMessage="Select" TabIndex="101" Filter="StartsWith"
                                                            HighlightTemplatedItems="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="add_type_id"
                                                            DataTextField="add_type_code" OnClientItemsRequested="rcbRepLocBranchOf_OnClientItemsRequested"
                                                            AppendDataBoundItems="true" DropDownWidth="150px" Width="90%" EnableLoadOnDemand="true"
                                                            OnClientSelectedIndexChanged="rcbAddTypeCode_OnClientSelectedIndexChanged">
                                                            <WebServiceSettings Path="SetupGroups.aspx" Method="GetAddressType">
                                                            </WebServiceSettings>
                                                            <HeaderTemplate>
                                                                <table>
                                                                    <tr>
                                                                        <td align="left" style="width: 80px;">
                                                                            <asp:Label ID="lblAddTypCode" runat="server" Text="Address Type">
                                                                            </asp:Label>
                                                                        </td>
                                                                    </tr>
                                                                </table>
                                                            </HeaderTemplate>
                                                            <ClientItemTemplate>
                                                            <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                                            </ClientItemTemplate>
                                                        </telerik:RadComboBox>
                                                        <asp:HiddenField ID="hfAddTypID" runat="server" />
                                                        <asp:Label ID="lblManAddTypeCode" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAddTypeCode" runat="server" ControlToValidate="rcbAddTypeCode"
                                                            ErrorMessage="Please select Address Type" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 65px" valign="top">
                                                        <asp:Label ID="lblAddress1" runat="server" Text="Address"></asp:Label>
                                                    </td>
                                                    <td style="width: 210px" valign="top">
                                                        <telerik:RadTextBox ID="rtbAddress1" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="102" MaxLength="60" Width="190px" Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblManAddress1" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAddress1" runat="server" ControlToValidate="rtbAddress1"
                                                            Display="Dynamic" ErrorMessage="Please enter Address" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 60px" valign="top">
                                                        <asp:Label ID="lblAddress2" runat="server" Text="Address 2"></asp:Label>
                                                    </td>
                                                    <td style="width: 200px" valign="top">
                                                        <telerik:RadTextBox ID="rtbAddress2" runat="server" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="103" MaxLength="60" Width="190px" Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table width="430px" style="table-layout: fixed;">
                                                <tr>
                                                    <td style="width: 80px" valign="top">
                                                        <asp:Label ID="lblCity" runat="server" Text="City"></asp:Label>
                                                    </td>
                                                    <td style="width: 140px" valign="top">
                                                        <telerik:RadTextBox ID="rtbCity" runat="server" MaxLength="30" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="104" Width="90px" Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblManCity" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvCity" runat="server" ControlToValidate="rtbCity"
                                                            Display="Dynamic" ErrorMessage="Please enter City" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 65px" valign="top">
                                                        <asp:Label ID="lblState" runat="server" Text="State"></asp:Label>
                                                    </td>
                                                    <td style="width: 100px" valign="top">
                                                        <telerik:RadTextBox ID="rtbState" runat="server" MaxLength="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="105" Width="60px" Style="text-transform: uppercase">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblManState" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvState" runat="server" ControlToValidate="rtbState"
                                                            Display="Dynamic" ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 20px" valign="top">
                                                        <asp:Label ID="lblAddrZip" runat="server" Text="Zip"></asp:Label>
                                                    </td>
                                                    <td style="width: 90px" valign="top">
                                                        <telerik:RadTextBox ID="rtbZip" runat="server" MaxLength="10" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            TabIndex="106" Width="60px">
                                                        </telerik:RadTextBox>
                                                        <asp:Label ID="lblManZip" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvZip" runat="server" ControlToValidate="rtbZip"
                                                            Display="Dynamic" ErrorMessage="Please enter Zip" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 90px" align="center" valign="top">
                                                        <asp:CheckBox ID="cbActiveFlag" runat="server" Checked="true" Text="Active?" TabIndex="107"
                                                            onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table width="430px" style="table-layout: fixed;">
                                                <tr>
                                                    <td style="width: 80px" valign="top">
                                                        <asp:Label ID="lblEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 140px" valign="top">
                                                        <telerik:RadDatePicker ID="rdpAdrEffDate" runat="server" Width="100px" AutoPostBack="false"
                                                            MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                            <DateInput ID="diAdrEffDate" runat="server" TabIndex="108" DisplayDateFormat="MM-dd-yyyy">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <asp:Label ID="lblManEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                        <br />
                                                        <asp:RequiredFieldValidator ID="rfvAdrEffDate" runat="server" ControlToValidate="rdpAdrEffDate"
                                                            Display="Dynamic" ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgAddress"></asp:RequiredFieldValidator>
                                                    </td>
                                                    <td style="width: 65px" valign="top" nowrap="nowrap">
                                                        <asp:Label ID="lblTermDate" runat="server" Text="Term Date"></asp:Label>
                                                    </td>
                                                    <td style="width: 385px" valign="top" nowrap="nowrap">
                                                        <telerik:RadDatePicker ID="rdpAdrTermDate" runat="server" Width="100px" AutoPostBack="false"
                                                            MinDate="01/01/1800" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                            <DateInput ID="DateInput2" runat="server" TabIndex="109" DisplayDateFormat="MM-dd-yyyy">
                                                                <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                            </DateInput>
                                                        </telerik:RadDatePicker>
                                                        <br />
                                                        <asp:CompareValidator ID="cvAdrTermDate" runat="server" ControlToCompare="rdpAdrEffDate"
                                                            ErrorMessage="Term date must be greater than or equal to effective date" Display="Dynamic"
                                                            Operator="GreaterThanEqual" ControlToValidate="rdpAdrTermDate" ForeColor="Red"
                                                            ValidationGroup="vgAddress" Type="Date"></asp:CompareValidator>
                                                    </td>
                                                    <td></td>
                                                    <td></td>
                                                </tr>
                                            </table>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td>
                                            <table>
                                                <tr align="center">
                                                    <td width="250px"></td>
                                                    <td colspan="4" align="center" valign="top">
                                                        <telerik:RadButton ID="rbAddrSave" runat="server" Text="Save" AutoPostBack="false"
                                                            TabIndex="111" ValidationGroup="vgAddress" OnClientClicked="rbAddrSave_OnClientClicked"
                                                            Width="100px" CausesValidation="true">
                                                        </telerik:RadButton>
                                                        <telerik:RadButton ID="rbAddrCancel" runat="server" Text="Cancel" AutoPostBack="false"
                                                            Width="100px" TabIndex="112" CausesValidation="false" OnClientClicked="rbAddrCancel_OnClientClicked">
                                                        </telerik:RadButton>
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
            </table>
            <table id="tblGrpContWind" runat="server" width="100%" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwContacts" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Contact" Behaviors="Move, Close" Width="550px" Height="220px">
                            <ContentTemplate>
                                <table id="tblConDetails" runat="server" width="100%">
                                    <tr align="left">
                                        <td valign="top" style="width: 50px;">
                                            <asp:Label ID="lblConType" runat="server" Text="Type:"></asp:Label>
                                        </td>
                                        <td id="tdConItem" runat="server" valign="top" colspan="2">
                                            <telerik:RadComboBox ID="rcbContactTypes" runat="server" EmptyMessage="Select" DataValueField="con_typ_id"
                                                EnableLoadOnDemand="true" MarkFirstMatch="true" DataTextField="con_typ_code"
                                                OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequested="rcbRepLocBranchOf_OnClientItemsRequested"
                                                AppendDataBoundItems="true" Filter="StartsWith" Width="150px" TabIndex="1">
                                                <WebServiceSettings Path="SetupGroups.aspx" Method="GetContactTypes">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManConType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvConType" runat="server" ControlToValidate="rcbContactTypes"
                                                InitialValue="" ErrorMessage="Please select Contact Type" ForeColor="Red" ValidationGroup="vgContacts"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td>
                                            <asp:Label ID="lblConTypItem" runat="server" SkinID="NoBold" Style="display: none;"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 50px;">
                                            <asp:Label ID="lblSSN" runat="server" Text="SSN:"></asp:Label>
                                        </td>
                                        <td valign="top" style="border: 0px; width: 162px;">
                                            <asp:ImageButton ID="imgbtnFindParty" runat="server" ImageUrl="~/Picture/FindImageTrans.png"
                                                Width="18px" Height="18px" OnClientClick="return imgbtnFindParty_OnClientClick(this)"
                                                TabIndex="2" />
                                            <telerik:RadTextBox ID="rtbSSN" runat="server" SkinID="NoBold" Width="128px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                onkeydown="PreventBackSpaceTemp(this, event);" ClientEvents-OnBlur="rtbSSN_OnBlur" MaxLength="12">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblErrSSn" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvSSn" runat="server" ControlToValidate="rtbSSN"
                                                ErrorMessage="Please select SSN" ForeColor="Red" ValidationGroup="vgContacts"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                            <uc:ucPartySearch ID="ucPartySearch" runat="server" />
                                        </td>
                                        <td valign="top" style="width: 60px;">
                                            <asp:Label ID="lblNameCaption" runat="server" Text="Name:"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 220px;">
                                            <telerik:RadTextBox ID="rtbSelName" runat="server" SkinID="NoBold" Width="220px"
                                                ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);"
                                                ReadOnly="true" MaxLength="12">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr align="left" style="width: 50px;">
                                        <td valign="top">
                                            <asp:Label ID="lblConEffDate" runat="server" Text="Eff Date:"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpConEffDate" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diConEffDate" runat="server" TabIndex="4">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblManConEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvConEffDate" runat="server" ControlToValidate="rdpConEffDate"
                                                ErrorMessage="Please enter Eff Date" ForeColor="Red" ValidationGroup="vgContacts"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 60px;">
                                            <asp:Label ID="lblConTermDate" runat="server" Text="Term Date:"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 220px;">
                                            <telerik:RadDatePicker ID="rdpConTermDate" runat="server" Width="100px" AutoPostBack="false"
                                                MinDate="01/01/1900" MaxDate="01/01/3000" DateInput-DateFormat="MM-dd-yyyy">
                                                <DateInput ID="diConTermDate" runat="server" TabIndex="5">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td colspan="3"></td>
                                        <td valign="top" style="width: 100px;">
                                            <asp:CompareValidator ID="cvValTermDate" runat="server" ControlToCompare="rdpConEffDate"
                                                ErrorMessage="Term date must be greater than or equal to effective date" Display="Dynamic"
                                                Operator="GreaterThanEqual" ControlToValidate="rdpConTermDate" ForeColor="Red"
                                                ValidationGroup="vgContacts" Type="Date"></asp:CompareValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 50px;">
                                            <asp:Label ID="lblConPortFlg" runat="server" Text="Portal?:"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <asp:CheckBox ID="cbConPortFlg" TabIndex="5" runat="server" onkeydown="return CheckBox_OnKeyDown(this, event);" />
                                        </td>
                                    </tr>
                                    <tr align="center">
                                        <td colspan="4" valign="top">
                                            <telerik:RadButton ID="rbConSave" runat="server" Text="Save" OnClientClicked="rbConSave_OnClientClicked"
                                                Width="100px" AutoPostBack="false" TabIndex="6" ValidationGroup="vgContacts">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbConCancel" runat="server" Text="Cancel" TabIndex="7" AutoPostBack="false"
                                                Width="100px" OnClientClicked="rbConCancel_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblContactInfo" runat="server" width="100%" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwContactInfo" runat="server" Modal="true" VisibleStatusbar="false"
                            Title="Add Contact Info" Behaviors="Move, Close" Width="900px" Height="150px">
                            <ContentTemplate>
                                <table id="tblConInfo" runat="server" width="100%">
                                    <tr align="left">
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConMethod" runat="server" Text="Contact Method"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConInfo" runat="server" Text="Info"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConInfoEffDate" runat="server" Text="Eff Date"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConInfoTermDate" runat="server" Text="Term Date"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConQualifier" runat="server" Text="Qualifier"></asp:Label>
                                        </td>
                                        <td style="width: 120px;" valign="top">
                                            <asp:Label ID="lblConNotes" runat="server" Text="Notes"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" style="width: 120px;">
                                            <telerik:RadComboBox ID="rcbConMethod" runat="server" DataValueField="con_inf_id"
                                                EnableLoadOnDemand="true" OnClientItemsRequesting="rcbConMethod_OnClientItemsRequesting"
                                                OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientSelectedIndexChanged="rcbConMethod_OnClientSelectedIndexChanged"
                                                AutoPostBack="false" HighlightTemplatedItems="true" DropDownWidth="800px" Width="120px"
                                                Filter="StartsWith" DataTextField="inf_typ_code" EmptyMessage="Select" MarkFirstMatch="true"
                                                TabIndex="1">
                                                <HeaderTemplate>
                                                    <table id="tblConHdr" width="800px" runat="server">
                                                        <tr>
                                                            <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                                <asp:Label ID="lblhdrCode" runat="server" Text="Code"></asp:Label>
                                                            </td>
                                                            <td align="center" style="width: 150px; max-width: 150px; min-width: 150px;">
                                                                <asp:Label ID="lblhdrInfo" runat="server" Text="Info">
                                                                </asp:Label>
                                                            </td>
                                                            <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                                <asp:Label ID="lblhdrEffDate" runat="server" Text="Eff Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 100px; max-width: 100px; min-width: 100px;" align="center">
                                                                <asp:Label ID="lblhdrTermDate" runat="server" Text="Term Date"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; max-width: 150px; min-width: 150px;" align="center">
                                                                <asp:Label ID="lblQualifier" runat="server" Text="Qualifier"></asp:Label>
                                                            </td>
                                                            <td style="width: 150px; max-width: 150px; min-width: 150px;" align="center">
                                                                <asp:Label ID="lblNotes" runat="server" Text="Notes"></asp:Label>
                                                            </td>
                                                        </tr>
                                                    </table>
                                                </HeaderTemplate>
                                                <ClientItemTemplate>
                                            <table>
                                                <tr>
                                                    <td style="width: 100px; max-width: 100px; min-width: 100px;">
                                                        #= Text #
                                                    </td>
                                                    <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                        #= Attributes.info #
                                                    </td>
                                                    <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                        #= Attributes.effective_date #
                                                    </td>
                                                    <td align="center" style="width: 100px; max-width: 100px; min-width: 100px;">
                                                        #= Attributes.termination_date #
                                                    </td>
                                                    <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                        #= Attributes.qualifier #
                                                    </td>
                                                    <td style="width: 150px; max-width: 150px; min-width: 150px;">
                                                        #= Attributes.notes #
                                                    </td>
                                                </tr>
                                            </table>
                                                </ClientItemTemplate>
                                                <WebServiceSettings Path="SetupGroups.aspx" Method="GetContactInfo">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblManConMethod" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvConMethod" runat="server" ControlToValidate="rcbConMethod"
                                                InitialValue="" ErrorMessage="Please select Contact Method" ForeColor="Red" ValidationGroup="vgContactInfo"
                                                Display="Dynamic"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top" style="width: 120px; vertical-align: top">
                                            <asp:Label ID="lblDtlConInfo" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConEffDate" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConTermDate" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConQlfer" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top" style="width: 120px;">
                                            <asp:Label ID="lblDtlConNotes" runat="server" Text="" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="center" colspan="5">
                                            <telerik:RadButton ID="rbConInfoSave" runat="server" Text="Save" TabIndex="5" ValidationGroup="vgContactInfo"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rbConInfoSave_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbConInfoCancel" runat="server" TabIndex="6" Text="Cancel"
                                                Width="100px" OnClientClicked="rbConInfoCancel_OnClientClicked" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwCSComment" runat="server" Title="CS Comments" Width="600px"
                            Modal="true" Height="200px" VisibleStatusbar="false" Behaviors="Close,Resize,Move">
                            <ContentTemplate>
                                <telerik:RadTextBox ID="rtbCSComment" ReadOnly="false" runat="server" TextMode="MultiLine"
                                    Width="575px" Height="150px" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table id="tblPortLnkDtls" runat="server" style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwPortalLinks" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="550px" Height="225px">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblWebsite" runat="server" Text="Actual Url Link"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbWebsite" runat="server" Wrap="false" MaxLength="2000"
                                                Width="400px" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfWebsite" runat="server" Text="*" ForeColor="Red">
                                            </asp:Label>
                                            </br>
                                        <asp:RequiredFieldValidator ID="rfvWebsite" runat="server" ControlToValidate="rtbWebsite"
                                            Display="Dynamic" ErrorMessage="Please enter Actual Url Link" ForeColor="Red" ValidationGroup="vgportalLinks"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>

                                     <%-- adding Display Links Column Begin--%>
                                     <tr>
                                        <td>
                                            <asp:Label ID="lblDisplayLinkAs" runat="server" Text="Display Link As"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbDisplaylLinkAs" runat="server" Wrap="false" MaxLength="500"
                                                Width="400px" TabIndex="1" ClientEvents-OnKeyPress="RestrictEnterKey">
                                            </telerik:RadTextBox>
                                           
                                            </br>
                                        </td>
                                    </tr>

                                     <%-- adding Display Links Column End--%>
                                    <tr>
                                        <td>
                                            <asp:Label ID="lblPortLnkDesc" runat="server" Text="Description"></asp:Label>
                                        </td>
                                        <td>
                                            <telerik:RadTextBox ID="rtbPortLnkDescription" runat="server" Width="400px" MaxLength="500"
                                                Height="70px" TabIndex="2" ClientEvents-OnKeyPress="RestrictEnterKey" TextMode="MultiLine">
                                            </telerik:RadTextBox>
                                            <asp:Label ID="lblrfPortLnkDescription" runat="server" Text="*" SkinID="clserror">
                                            </asp:Label>
                                            <br>
                                            <asp:RequiredFieldValidator ID="rfvPortalLnkDescription" runat="server" ControlToValidate="rtbPortLnkDescription"
                                                Display="Dynamic" ErrorMessage="Please enter Description" ForeColor="Red" ValidationGroup="vgportalLinks"></asp:RequiredFieldValidator>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="center" colspan="2">
                                            <telerik:RadButton ID="rbSaveGrpPortLnk" runat="server" Text="Save" TabIndex="3"
                                                Width="100px" ValidationGroup="vgportalLinks" AutoPostBack="false" OnClientClicked="rbSaveGrpPortLnk_OnClientClicked">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelGrpPortLnk" runat="server" TabIndex="4" Text="Cancel"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rbCancelGrpPortLnk_OnClientClicked">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <table style="display: none;">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwGrpAltKeys" runat="server" Modal="true" VisibleStatusbar="false"
                            Behaviors="Move, Close" Width="600px" Height="250px">
                            <ContentTemplate>
                                <table>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblAltKeys" runat="server" Text="Alt Keys: "></asp:Label>
                                        </td>
                                        <td id="tdrcbAltKeyName" runat="server" valign="top">
                                            <telerik:RadComboBox ID="rcbAltKeyName" runat="server" EnableLoadOnDemand="true"
                                                ChangeTextOnKeyBoardNavigation="true" AutoPostBack="false" TabIndex="301" DataTextField="name"
                                                DataValueField="obj_cls_id" MarkFirstMatch="True" HighlightTemplatedItems="True"
                                                DropDownWidth="350px" Width="200px" OnClientItemsRequested="rcbRepLocBranchOf_OnClientItemsRequested"
                                                EmptyMessage="Select" Filter="StartsWith" OnClientSelectedIndexChanged="rcbAltKeyName_OnClientSelectedIndexChanged"
                                                OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <WebServiceSettings Path="SetupGroups.aspx" Method="GetObjClassification">
                                                </WebServiceSettings>
                                                <ClientItemTemplate>
                                               <table >
                                                        <tr>
                                                            <td align="left" style="width: 80px;">
                                                               #= Text #
                                                            </td> 
                                                        </tr>
                                                    </table>
                                                </ClientItemTemplate>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvAltKeys" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAltKeys" runat="server" Display="Dynamic" ControlToValidate="rcbAltKeyName"
                                                InitialValue="" ErrorMessage="Please select Alt Key" ForeColor="Red" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                        </td>
                                        <td id="tdlblTxtAltKeyName" runat="server" valign="top">
                                            <asp:Label ID="lblTxtAltKeyName" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblAltKeyValue" runat="server" Text="Value: "></asp:Label>
                                        </td>
                                        <td id="tdrcbValue" runat="server" valign="top">
                                            <telerik:RadComboBox ID="rcbValue" runat="server" AppendDataBoundItems="false" TabIndex="302"
                                                DropDownWidth="200px" OnClientDropDownOpened="rcbValue_OnClientDropDownOpened"
                                                OnClientSelectedIndexChanged="rcbValue_OnClientSelectedIndexChanged" OnClientItemsRequested="rcbValue_OnClientItemsRequested"
                                                OnClientItemsRequesting="rcbValue_OnClientItemsRequesting" Width="180px" MarkFirstMatch="true"
                                                EmptyMessage="Select" OnClientKeyPressing="rcb_OnClientKeyPressing">
                                                <WebServiceSettings Path="~/wsBackStage.asmx" Method="GetAltKeysValue">
                                                </WebServiceSettings>
                                            </telerik:RadComboBox>
                                            <asp:Label ID="lblrfvValue" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="rfvAltValue" runat="server" ControlToValidate="rcbValue"
                                                InitialValue="" ErrorMessage="Please select Value" ForeColor="Red" Display="Dynamic"
                                                ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                        </td>
                                        <td id="tdlblTxtValue" runat="server" valign="top">
                                            <asp:Label ID="lblTxtValue" runat="server" SkinID="NoBold"></asp:Label>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblAltEffDate" runat="server" Text="Eff Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpAltKyEffDate" runat="server" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                Culture="en-US" Width="100px">
                                                <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="303">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                            <asp:Label ID="lblrfvEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                            <br />
                                            <asp:RequiredFieldValidator ID="EffDate" runat="server" ControlToValidate="rdpAltKyEffDate"
                                                ErrorMessage="Please enter Eff Date" ForeColor="Red" Display="Dynamic" ValidationGroup="vgAltKeys"></asp:RequiredFieldValidator>
                                        </td>
                                        <td valign="top">
                                            <asp:Label ID="lblAltTermDate" runat="server" Text="Term Date: "></asp:Label>
                                        </td>
                                        <td valign="top">
                                            <telerik:RadDatePicker ID="rdpAltKyTermDate" MaxDate="01-01-3000" MinDate="01-01-1800"
                                                runat="server" Culture="en-US" Width="100px">
                                                <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" DisplayDateFormat="MM-dd-yyyy"
                                                    TabIndex="304">
                                                    <ClientEvents OnKeyPress="RestrictEnterKey" />
                                                </DateInput>
                                            </telerik:RadDatePicker>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top">
                                            <asp:Label ID="lblAltNotes" runat="server" Text="Notes: "></asp:Label>
                                        </td>
                                        <td colspan="3">
                                            <telerik:RadTextBox ID="rtbNotes" Style="text-transform: uppercase" runat="server"
                                                TabIndex="305" MaxLength="80" Resize="None" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                Width="450px" TextMode="MultiLine" Height="70px">
                                            </telerik:RadTextBox>
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="top" align="center" colspan="4">
                                            <telerik:RadButton ID="rbSaveAltKey" runat="server" Text="Save" TabIndex="306" ValidationGroup="vgAltKeys"
                                                Width="100px" AutoPostBack="false" OnClientClicked="rbSaveAltKey_OnClientClicked"
                                                OnClientClicking="rbSaveAltKey_OnClientClicking">
                                            </telerik:RadButton>
                                            <telerik:RadButton ID="rbCancelAltKey" runat="server" TabIndex="307" Text="Cancel"
                                                Width="100px" OnClientClicked="rbCancelAltKey_OnClientClicked" AutoPostBack="false">
                                            </telerik:RadButton>
                                        </td>
                                    </tr>
                                </table>
                            </ContentTemplate>
                        </telerik:RadWindow>
                    </td>
                </tr>
            </table>
            <%-- <table>
            <tr>
                <td>

                </td>
            </tr>
        </table>--%>
                       <table style="display: none">
                <tr>
                    <td>
                        <telerik:RadWindow ID="rwDoceboPowerUser" runat="server" Modal="true" VisibleStatusbar="false" Behaviors="Move,Close"
                            KeepInScreenBounds="true" Width="430px" Height="140px" OnClientClose="rwDoceboPowerUser_OnClientClose">
                <ContentTemplate>
                    <table>
                        <tr>
                            <td style="padding-top: 10px; width: 114px">
                                <asp:Label ID="lblportalUserName" runat="server" Text="Portal Username: "></asp:Label>
                            </td>
                            <td style="padding-top: 10px; padding-left: 2px;">
                                <telerik:RadComboBox ID="rcbPortalUser" runat="server" Width="208px" EnableVirtualScrolling="true" AutoPostBack="false" EnableLoadOnDemand="true" DataValueField="port_user_id" DataTextField="username"
                                    HighlightTemplatedItems="true" AppendDataBoundItems="true" DropDownWidth="550px" MarkFirstMatch="true" CheckBoxes="true" 
                                    OnClientKeyPressing="rcb_OnClientKeyPressing" OnClientItemsRequesting="rcbPortalUser_OnClientItemsRequesting" OnClientItemChecked="rcbPortalUser_OnClientItemChecked"
                                    OnClientItemsRequested="rcbRepLocBranchOf_OnClientItemsRequested" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true" EnableTextSelection="true">
                                    <HeaderTemplate>
                                        <table>
                                            <tr>
                                                <td align="left" style="width: 150px; padding-left: 37px; vertical-align: top">
                                                    <asp:Label ID="lblUserName" runat="server" Text="User Name">
                                                    </asp:Label>
                                                </td>
                                                <td align="left" style="width: 100px; vertical-align: top">
                                                    <asp:Label ID="lbllocation" runat="server" Text="Location">
                                                    </asp:Label>
                                                </td>
                                                <td style="vertical-align: top" align="left">
                                                    <asp:Label ID="lblRoles" runat="server" Text="Roles">
                                                    </asp:Label>
                                                </td>
                                            </tr>
                                        </table>
                                    </HeaderTemplate>
                                    <ClientItemTemplate>
                                            <ul>
                                                        <li class="column1">#= Text #</li>
                                                        <li class="column2">#= Attributes.location #</li>                                                                                                                                              
                                                        <li class="column3">#= Attributes.user_role #</li>                                                                                                                                              
                                             </ul>  
                                    </ClientItemTemplate>
                                    <WebServiceSettings Path="SetupGroups.aspx" Method="DoceboPortalUserName"></WebServiceSettings>
                                </telerik:RadComboBox>
                                <asp:Label ID="lblrfPortalUser" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <br />
                                <asp:RequiredFieldValidator ID="rfvPortalUser" runat="server" ControlToValidate="rcbPortalUser"
                                    Display="Dynamic" ValidationGroup="vgDocebousers" ForeColor="Red" ErrorMessage="Please select Portal User"></asp:RequiredFieldValidator>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="3" align="center" style="width: 500px; padding-top: 10px; padding-left: 25px;">
                                <telerik:RadButton ID="rbRWDoceboSave" runat="server" Text="Save" AutoPostBack="false" ToolTip=" Save " Width="80px" TabIndex="3" OnClientClicking="rbRWDoceboSave_OnClientClicking">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbRWDoceboCancel" runat="server" Text="Cancel" AutoPostBack="false" ToolTip="Cancel" Width="80px" TabIndex="4" OnClientClicked="rbRWDoceboCancel_OnClientClicked">
                                </telerik:RadButton>
                            </td>
                        </tr>
                    </table>
                </ContentTemplate>
            </telerik:RadWindow>
               </td>
                </tr>
            </table>

            <asp:Button ID="btnGrp" runat="server" Style="display: none;" />
            <div id="divAttach" runat="server" style="display: none;">
                <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
            </div>
        </div>
        <div id="divNote" runat="server" style="display: none;">
            <uc:ucClientNote ID="ucClientNotes" runat="server" />
        </div>
    </form>
</body>
</html>
