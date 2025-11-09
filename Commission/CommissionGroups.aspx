<%@ Page Language="VB" AutoEventWireup="false" CodeFile="CommissionGroups.aspx.vb"
    Inherits="Commission_CommissionGroups" %>

<%@ Register Src="~/Tools/ucHotKeys.ascx" TagName="ucHotKeys" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucSearchCommGroups.ascx" TagName="SearchCommGroups" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucCommGroupForGrid.ascx" TagName="ucCommGroupForGrid" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucParties.ascx" TagName="ucParties" TagPrefix="uc" %>
<%@ Register Src="~/Tools/ucClientAttachments.ascx" TagName="ucClientAttachments"
    TagPrefix="uc" %>
<!DOCTYPE html PUBLIC "-//W3C//DTD XHTML 1.0 Transitional//EN" "http://www.w3.org/TR/xhtml1/DTD/xhtml1-transitional.dtd">
<html xmlns="http://www.w3.org/1999/xhtml">
<head runat="server">
    <title></title>
    <link href="../Styles/BackStage_CommonStyles.css" rel="Stylesheet" type="text/css" />
</head>
<body>
    <form id="fmCommissionGroups" runat="server">
    <telerik:RadScriptManager ID="rsmCommissionGroups" runat="server" EnablePageMethods="true">
        <Scripts>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.Core.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQuery.js">
            </asp:ScriptReference>
            <asp:ScriptReference Assembly="Telerik.Web.UI" Name="Telerik.Web.UI.Common.jQueryInclude.js">
            </asp:ScriptReference>
        </Scripts>
    </telerik:RadScriptManager>
    <telerik:RadAjaxLoadingPanel ID="ralpCommissionGroups" runat="server">
    </telerik:RadAjaxLoadingPanel>
    <telerik:RadAjaxManager ID="ramCommissionGroups" runat="server">
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divCommissionGroups">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divCommissionGroups" LoadingPanelID="ralpCommissionGroups" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="tblAttachmtDetails">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDetails" LoadingPanelID="ralpCommissionGroups" />
                    <telerik:AjaxUpdatedControl ControlID="tblAttachmtDtl" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
        <AjaxSettings>
            <telerik:AjaxSetting AjaxControlID="divHotKeys">
                <UpdatedControls>
                    <telerik:AjaxUpdatedControl ControlID="divHotKeys" LoadingPanelID="ralpCommissionGroups" />
                </UpdatedControls>
            </telerik:AjaxSetting>
        </AjaxSettings>
    </telerik:RadAjaxManager>
    <telerik:RadScriptBlock ID="rsbCommissionGroups" runat="server">
        <script type="text/javascript">

            var AllowRowSelect = "Y";
            var SelectedIndex;
            var DateFilter = "N";

            function imgFind_OnClientClicked(sender, args) {
                var rgCoomGrps = $find("<%= rgCoomGrps.ClientID %>").get_masterTableView();

                if ((rgCoomGrps.get_editItems().length > 0) || (rgCoomGrps.get_insertItem() != null)) {
                    alert("Please save or cancel the Group changes");
                    return false;
                }
                else if (rgCoomGrps.get_dataItems().length >= 0) {
                    ucSearchCommGroup();
                    return false;
                }
                else {
                    return false;
                }
            }

            // Added by Yogesh on 02-23-2016 Redirect to WelcomeScreen
            function RedirectToWelcomeScreen() {
                var url = location.href;
                var urlparts = url.split("/");
                var refloc = '';
                if (urlparts[2].substr(9, 1) == ":") {
                    refloc = "/" + urlparts[3];
                }
                window.top.location.href = urlparts[0] + "//" + urlparts[2] + refloc + "/WelcomeScreen.aspx";
            }

            function ucSearchCommGroupResult(CommGrpID, Name, ReceivableType, GrpID) {
                document.getElementById("<%= hfCommGrpID.ClientID %>").value = CommGrpID;
                var rgCoomGrps = $find("<%= rgCoomGrps.ClientID %>").get_masterTableView();
                document.getElementById("<%= btnselect.ClientID %>").click();

            }

            $(document).ready(function () { $("input").attr("autocomplete", "off"); });
            function pageLoad() {
                rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                if (document.getElementById("hfCommGrpID").value != "") {
                    if (rgPlans.get_selectedItems().length != 0) {
                        document.getElementById("<%=hfCommPlnId.ClientID%>").value = rgPlans.get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                        BindCommPlans();
                    } else {
                        if (document.getElementById("<%=hfCommPlnId.ClientID%>").value != "" && document.getElementById("<%=hfCommPlnId.ClientID%>").value != undefined)
                            BindCommPlans();
                    }
                }

                var editItem = "";
                if (rgPlans.get_editItems().length > 0) {
                    editItem = rgPlans.get_editItems()[0].get_element();
                }
                else if (rgPlans.get_insertItem() != null) {
                    editItem = rgPlans.get_insertItem();
                }
                if (editItem != "") {
                    var rcbCommPlnTypes = $telerik.findControl(editItem, "rcbCommPlnTypes");
                    rcbCommPlnTypes.selectText(0, rcbCommPlnTypes.get_text().length);
                }
            }

            window.onresize = function () {
                rgPlans_OnGridCreated($find("<%= rgPlans.ClientID %>"), '');
            }
            function rgPlans_OnGridCreated(sender, args) {
                var browserWindowheight = window.innerHeight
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


                var scrollArea = $find("<%= rgPlans.ClientID %>").GridDataDiv;
                var provdecidedHt = browserWinHeight - 330;
                var dataHeight = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_element().clientHeight;



                if (scrollArea != null) {
                    if (provdecidedHt > dataHeight) {
                        scrollArea.style.height = dataHeight + 17 + "px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.style.marginRight = "0px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%"
                    }

                    else {
                        scrollArea.style.height = provdecidedHt + "px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.style.marginRight = "17px";
                        $find("<%= rgPlans.ClientID %>").GridHeaderDiv.getElementsByTagName("table")[0].style.width = "100%";
                    }
                }
            }




            function AddPlanAddNewRcrdBn_OnClientClick(sender) {
                if (document.getElementById("<%= hfCommGrpID.ClientID %>").value == "") {
                    alert("Please add or select Commission Group");
                    return false;

                }


                else if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
                    alert("Please save or cancel the Changes");
                    return false;
                }

            }




            function rcbCarrier_OnClientSelectedIndexChanged(sender, args) {
                var rtbCarrier = $find("<%= rtbCarrier.ClientID %>");
                var rtbNumCarrier = $find("<%= rtbNumCarrier.ClientID %>");
                var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                rtbCarrier.set_value(name);
                rtbNumCarrier.set_value(sender.get_text());
                document.getElementById("<%= hfCarId.ClientID %>").value = sender.get_value();

            }

            function rcbCarrier_OnClientTextChange(sender, args) {

                if (sender.get_text() == "") {

                    $find("<%= rtbCarrier.ClientID %>").set_value("");
                }
            }

            function rcbCarrier_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'COMM_CARR'";
            }

            function rcbAgency_OnClientSelectedIndexChanged(sender, args) {
                var rtbAgency = $find("<%= rtbAgency.ClientID %>");
                var rtbNumAgency = $find("<%= rtbNumAgency.ClientID %>");
                var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                rtbAgency.set_value(name);
                rtbNumAgency.set_value(sender.get_text());
                document.getElementById("<%= hfCarAgency.ClientID %>").value = sender.get_value();
            }

            function rcbAgency_OnClientTextChange(sender, args) {

                if (sender.get_text() == "") {

                    $find("<%= rtbAgency.ClientID %>").set_value("");
                }
            }

            function rcbAgency_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'AGY'";
            }

            function rcbAgent_OnClientSelectedIndexChanged(sender, args) {
                var rtbAgent = $find("<%= rtbAgent.ClientID %>");
                var rtbNumAgent = $find("<%= rtbNumAgent.ClientID %>");
                var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                rtbAgent.set_value(name);
                rtbNumAgent.set_value(sender.get_text());
                document.getElementById("<%= hfCarAgent.ClientID %>").value = sender.get_value();
            }

            function rcbAgent_OnClientTextChange(sender, args) {

                if (sender.get_text() == "") {

                    $find("<%= rtbAgent.ClientID %>").set_value("");
                }
            }

            function rcbAgent_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'AGN'";
            }

            function rcbRegAgent_OnClientSelectedIndexChanged(sender, args) {
                var rtbRegAgent = $find("<%= rtbRegAgent.ClientID %>");
                var rtbNumRegAgent = $find("<%= rtbNumRegAgent.ClientID %>");
                var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                rtbRegAgent.set_value(name);
                rtbNumRegAgent.set_value(sender.get_text());
                document.getElementById("<%= hfRegAgent.ClientID %>").value = sender.get_value();
            }


            function rcbRegAgent_OnClientTextChange(sender, args) {
                if (sender.get_text() == "") {

                    $find("<%= rtbRegAgent.ClientID %>").set_value("");
                }
            }

            function rcbRegAgent_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'AGN'";
            }

            function rcbReffBy_OnClientSelectedIndexChanged(sender, args) {
                var rtbReffBy = $find("<%= rtbRefBy.ClientID %>");
                var rtbNumReffBy = $find("<%= rtbNumRefBy.ClientID %>");
                var name = sender.get_selectedItem().get_attributes().getAttribute("name");
                rtbReffBy.set_value(name);
                rtbNumReffBy.set_value(sender.get_text());
                document.getElementById("<%= hfReffBy.ClientID %>").value = sender.get_value();
            }

            function rcbReffBy_OnClientTextChange(sender, args) {
                if (sender.get_text() == "") {

                    $find("<%= rtbRefBy.ClientID %>").set_value("");
                }

            }

            function rcbReffBy_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
                args.get_context()["partyTypes"] = "'AGN'";
            }

            function cvCarrier_ClientValidationFunction(sender, args) {

                var rcbCarrier = $find(sender.id.replace("cvCarrier", "ucParCarrier_rcbParties"));

                if (rcbCarrier.get_value() == "") {
                    args.IsValid = false;
                }
                else {

                    args.IsValid = true;
                }
            }


            function cvAgency_ClientValidationFunction(sender, args) {
                var rcbAgency = $find(sender.id.replace("cvAgency", "ucParAgency_rcbParties"));

                if (rcbAgency.get_value() == "") {
                    args.IsValid = false;
                }
                else {

                    args.IsValid = true;
                }

            }

            function cvAgent_ClientValidationFunction(sender, args) {
                var rcbAgent = $find(sender.id.replace("cvAgent", "ucParAgent_rcbParties"));

                if (rcbAgent.get_value() == "") {
                    args.IsValid = false;
                }
                else {

                    args.IsValid = true;
                }


            }

            function cvRegAgent_ClientValidationFunction(sender, args) {


                var rcbRegAgent = $find(sender.id.replace("cvRegAgent", "ucParRegAgent_rcbParties"));

                if (rcbRegAgent.get_value() == "") {
                    args.IsValid = false;
                }
                else {

                    args.IsValid = true;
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

            function rcbCommPlnTypes_OnClientKeyPressing(sender, args) {
                if (sender.get_highlightedItem() != null) {
                    if (args.get_domEvent().keyCode == "9") {
                        sender.set_text(sender.get_highlightedItem().get_text());


                    }
                }


            }



            function imgbtnAttach_OnClientClick(sender) {
                if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
                    alert("Please save or cancel the Changes");
                    return false;
                }
                if ($find("<%= rgCoomGrps.ClientID %>").get_masterTableView().get_dataItems().length > 0) {
                    // Modified by Nandhinidevi on 25-oct-2016
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCurrentContextAttchmtId").value = "COMM_GRP_ID"
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfCommgrpId").value = document.getElementById("<%= hfCommGrpID.ClientID %>").value;
                    document.getElementById("<%= ucClientAttachments.ClientID %>" + "_hfShowHierarchy").value = "N";

                    var hfCommgrpName = document.getElementById("<%= hfCommgrpName.ClientID%>").value;
                    document.getElementById("<%= ucClientAttachments.ClientID %>_rwAttachment_C_hfAttWndTitle").value = " Attachments - Group Name: " + hfCommgrpName;
                    $find("<%= ucClientAttachments.ClientID %>_rwAttachment").show();
                    GetBindAttachments();
                    return false;
                }
                else {
                    alert("Please select a group or save if this is a new group");
                }
                return false;
            }

            function rcbCommGrpNoRecord_OnClientSelectedIndexChanged(sender, args) {
                document.getElementById("<%= hfCommGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
            }



            function rcbCommGrp_OnClientSelectedIndexChanged(sender, args) {

                document.getElementById("<%= hfCommGrpID.ClientID %>").value = sender.get_selectedItem().get_value();
                document.getElementById("<%= btnselect.ClientID %>").click();
            }

            function rgCoomGrps_OnCommand(sender, args) {

                if (args.get_commandName() == "Update" || args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("vgCommGroup")) {
                        args.set_cancel(true);
                    }
                }

                if (args.get_commandName() == "CancelUpdate" || args.get_commandName() == "CancelInsert") {
                    args.set_cancel(false);
                }


                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }

                }
            }

            function rgPlans_OnRowClick(sender, args) {
                if (sender.get_masterTableView().get_selectedItems().length > 0) {
                    SelectedIndex = sender.get_masterTableView().get_selectedItems()[0].get_itemIndex();
                }

            }

            //            function rgPlans_OnRowSelecting(sender, args) {
            //                if (AllowRowSelect == "Y") {
            //                    if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
            //                        alert("Please save or cancel the Changes");
            //                        sender.ClientSettings.EnablePostBackOnRowClick = false;
            //                        args.set_cancel(true);
            //                        AllowRowSelect = "N";
            //                        sender.get_masterTableView().get_dataItems()[SelectedIndex].set_selected(true);
            //                        AllowRowSelect = "Y"
            //                    }
            //                }


            //            }

            function rgPlans_OnRowSelected(sender, args) {
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                if (document.getElementById("hfInitInsert").value != "") {
                    return false;
                }
                else {
                    BindCommPlans();
                }
            }


            function imgAddNew_OnClientClick(sender) {
                if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
                    alert("Please save or cancel the Changes");
                    return false;
                }

            }


            function rgPlans_OnCommand(sender, args) {
                if (args.get_commandName() == "Update" || args.get_commandName() == "PerformInsert") {
                    if (!Page_ClientValidate("VgCommPlans")) {
                        args.set_cancel(true);
                    }
                }

                if (args.get_commandName() == "CancelUpdate" || args.get_commandName() == "CancelInsert") {
                    Page_BlockSubmit = false;
                }

                if (args.get_commandName() == "Edit") {
                    if (document.getElementById("<%=hfRowSelect.ClientID %>").value == "Yes") {
                        alert("Please save or cancel the Changes");
                        args.set_cancel(true);
                    }

                }
                if (args.get_commandName() == "Delete") {
                    sender.get_masterTableView().selectItem(sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].get_element());
                    if (!confirm("Are you sure you want to delete the Plan Type - " + sender.get_masterTableView().get_dataItems()[args.get_commandArgument()].getDataKeyValue("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE") + "?")) {
                        args.set_cancel(true);
                    }
                }

                if (args.get_commandName() == "Filter") {
                    if (document.getElementById("<%= hfFilterdate.ClientID %>").value == "NO") {
                        args.set_cancel(true);
                    }
                }
            }


            // Added By Vignesh Babu.S.S on 04-14-2017 -- Begin 
            function rcbCommPlnTypes_OnClientItemsRequesting(sender, args) {
                args.get_context()["matchStr"] = sender.get_text();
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

            // Added By Vignesh Babu.S.S on 04-14-2017 -- End 

            // Added By shabitha for F4, F6 and F8 Option // 

            function CommGridKeyDown(sender, args) {

                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyAllField %>') {
                    document.getElementById("<%= rbF4Option.ClientID %>").click();
                    args.preventDefault();
                }
                else if (args.keyCode == '<%= Resources.ShortCutKeys.AddNewRecord %>') {
                    document.getElementById("<%= rbF6Option.ClientID %>").click();
                    args.preventDefault();
                }
                else if (args.keyCode == 119) {
                    document.getElementById("<%=hfFilterdate.ClientID %>").value = "YES";
                    lnkPlnF8Option_OnClientClick('', '');
                    args.preventDefault();
                }
            }


            // Controls Bind Function  Added by Shabitha ///

            function BindCommPlans() {
                $find('<%= ralpCommissionGroups.ClientID %>').show('<%= tblCommGrpPLans.ClientID %>');
                if ($find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems().length != 0) {
                    document.getElementById("<%=hfCommPlnId.ClientID%>").value = $find("<%= rgPlans.ClientID %>").get_masterTableView().get_selectedItems()[0].getDataKeyValue("COMM_PLN_ID");
                }
                PageMethods.GetCommPlans(document.getElementById("<%=hfCommPlnId.ClientID%>").value, GetCommPlansSuccess, GetCommPlansFailure);
                return false;
            }

            function GetCommPlansSuccess(result) {
                if (result["ErrMsg"] == "SUCCESS") {
                    document.getElementById("<%= hfCarId.ClientID %>").value = result["CarPtyid"];
                    $find("<%= ucParCarrier.ClientID%>_rcbParties").set_text(result["carPtyNum"]);
                    $find("<%= ucParCarrier.ClientID%>_rcbParties").set_value(result["CarPtyid"]);
                    $find("<%= rtbCarrier.ClientID %>").set_value(result["carPtyName"]);
                    $find("<%= rtbNumCarrier.ClientID %>").set_value(result["carPtyNum"]);

                    document.getElementById("<%= hfCarAgency.ClientID %>").value = result["AgencyPtyid"];
                    $find("<%= ucParAgency.ClientID%>_rcbParties").set_text(result["agencyPtyNum"]);
                    $find("<%= ucParAgency.ClientID%>_rcbParties").set_value(result["AgencyPtyid"]);
                    $find("<%= rtbAgency.ClientID %>").set_value(result["agencyPtyName"]);
                    $find("<%= rtbNumAgency.ClientID %>").set_value(result["agencyPtyNum"]);

                    document.getElementById("<%= hfCarAgent.ClientID %>").value = result["AgentPtyid"];
                    $find("<%= ucParAgent.ClientID%>_rcbParties").set_text(result["agentPtyNum"]);
                    $find("<%= ucParAgent.ClientID%>_rcbParties").set_value(result["AgentPtyid"]);
                    $find("<%= rtbAgent.ClientID %>").set_value(result["agentPtyName"]);
                    $find("<%= rtbNumAgent.ClientID %>").set_value(result["agentPtyNum"]);

                    document.getElementById("<%= hfRegAgent.ClientID %>").value = result["regAgentid"];
                    $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_text(result["RegAgNum"]);
                    $find("<%= ucParRegAgent.ClientID%>_rcbParties").set_value(result["regAgentid"]);
                    $find("<%= rtbRegAgent.ClientID %>").set_value(result["RegAgName"]);
                    $find("<%= rtbNumRegAgent.ClientID %>").set_value(result["RegAgNum"]);

                    document.getElementById("<%= hfReffBy.ClientID %>").value = result["refPtyid"];
                    $find("<%= ucParRefBy.ClientID%>_rcbParties").set_text(result["RefAgNum"]);
                    $find("<%= ucParRefBy.ClientID%>_rcbParties").set_value(result["refPtyid"]);
                    $find("<%= rtbRefBy.ClientID %>").set_value(result["RefAgName"]);
                    $find("<%= rtbNumRefBy.ClientID %>").set_value(result["RefAgNum"]);

                }
                else {
                    alert(result);
                }
                $find('<%= ralpCommissionGroups.ClientID %>').hide('<%= tblCommGrpPLans.ClientID %>');
            }

            function GetCommPlansFailure(result) {
                alert(result.get_message());
                $find('<%= ralpCommissionGroups.ClientID %>').hide('<%= tblCommGrpPLans.ClientID %>');
            }

            //    Added By shabitha for F4, F6 and F8 Option   -- End  //

            //                    Added By Shabitha for F3 Option         //


            function rcbCommPlnTypes_OnkeyDown(sender, args) {
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_text(rgPlans.get_selectedItems()[0].getDataKeyValue("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE"));
                            sender.control.set_value(rgPlans.get_selectedItems()[0].getDataKeyValue("COMM_PLN_TYP_ID"));
                        }
                        else {
                            alert("No selected records to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.clearSelection();
                            sender.control.set_text(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblCommPlanType").innerText);
                            sender.control.set_value(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].getDataKeyValue("COMM_PLN_TYP_ID"));
                        }
                        else {
                            alert("No Previous record found");
                        }
                    }
                    args.preventDefault();
                }

            }

            function rtbPolicyNo_OnKeyDown(sender, args) {
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_value(rgPlans.get_selectedItems()[0].getDataKeyValue("POLICY_NUMBER"));
                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_value(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblPolicyNo").innerText);
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }


            function rdpEffDate_OnKeyDown(sender, args) {

                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_selectedDate(new Date(rgPlans.get_selectedItems()[0].getDataKeyValue("EFFECTIVE_DATE")));
                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_selectedDate(new Date(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblEffDate").innerText));
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }


            function rdpRenewalDate_OnKeyDown(sender, args) {

                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_selectedDate(new Date(rgPlans.get_selectedItems()[0].getDataKeyValue("RENEWAL_DATE")));
                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_selectedDate(new Date(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblRenewDate").innerText));
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }


            function rdpTermDate_OnKeyDown(sender, args) {

                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            if (rgPlans.get_selectedItems()[0].getDataKeyValue("TERMINATION_DATE") == null) {
                                sender.control.set_selectedDate("");
                            }
                            else {
                                sender.control.set_selectedDate(new Date(rgPlans.get_selectedItems()[0].getDataKeyValue("TERMINATION_DATE")));
                            }

                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            if (rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblTermDate").innerText == "") {
                                sender.control.set_selectedDate("");
                            }
                            else {
                                sender.control.set_selectedDate(new Date(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblTermDate").innerText));
                            }
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }


            function ProductType_OnKeyDown(sender, args) {

                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;

                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_text(rgPlans.get_selectedItems()[0].getDataKeyValue("PRODUCT_TYPE"));

                        }
                        else {
                            alert("No Selected records found to copy value from ")
                        }

                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_text(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblProdType").innerText);
                        }
                        else {
                            alert("No Previous Record found");
                        }
                    }
                    args.preventDefault();
                }
            }

            function GroupType_OnKeyDown(sender, args) {

                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;

                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_text(rgPlans.get_selectedItems()[0].getDataKeyValue("GROUP_TYPE"));

                        }
                        else {
                            alert("No Selected records found to copy value from ")
                        }

                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_text(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblGrpType").innerText);
                        }
                        else {
                            alert("No Previous Record found");
                        }
                    }
                    args.preventDefault();
                }
            }



            function rntbProjPreAmnt_OnKeyDown(sender, args) {
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_value(rgPlans.get_selectedItems()[0].getDataKeyValue("PROJ_PREMIUM_AMOUNT"));
                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_value(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblProjPreAmnt").innerText);
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }

            function rntbProjHeadCount_OnKeyDown(sender, args) {
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_value(rgPlans.get_selectedItems()[0].getDataKeyValue("PROJ_HEADCOUNT"));
                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_value(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblProjHeadCount").innerText);
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }

            function rntbProjCommPercent_OnKeyDown(sender, args) {
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_value(rgPlans.get_selectedItems()[0].getDataKeyValue("PROJ_COMM_PERCENT"));
                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_value(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblProjCommPer").innerText);
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }



            function rntbProjCommAmnt_OnKeyDown(sender, args) {
                var rgPlans = $find("<%= rgPlans.ClientID %>").get_masterTableView();
                var selItems = rgPlans.get_selectedItems().length;
                if (args.keyCode == '<%= Resources.ShortCutKeys.CopyField %>') {
                    if (rgPlans.get_editItems().length == 0) {
                        if (selItems > 0) {
                            sender.control.set_value(rgPlans.get_selectedItems()[0].getDataKeyValue("PROJ_COMM_AMOUNT"));
                        }
                        else {
                            alert("No Selected records found to copy value from");
                        }
                    }
                    else {
                        if (rgPlans.get_selectedItems()[0].get_itemIndex() > 0) {
                            sender.control.set_value(rgPlans.get_dataItems()[rgPlans.get_selectedItems()[0].get_itemIndex() - 1].findElement("lblProjCommAmnt").innerText);
                        }
                        else {
                            alert("No previous record found");
                        }

                    }
                    args.preventDefault();
                }

            }


            // Hot Keys Added by Shabitha //

            function imgHotKeys_OnMouseOver(sender, args) {
                var radToolTip = $find("ucHotKeys" + "_rtHotKey");
                radToolTip.show();
                $telerik.findControl(document, "rtHotKey").set_targetControlID(sender.id);
                ShowHideHotKeys('N', 'Y', 'Y', 'Y', 'N', 'N', 'N', 'N', 'N', 'N', 'N');
            }

            // Added By shabitha for Get Plans Button    // 


            function lnkPlnF8Option_OnClientClick(sender) {
                if (document.getElementById("hfCommGrpID").value == "") {
                    alert("Please Select Group for Plans");
                }
                else {

                    $find("<%= rbF8Option.ClientID %>").click();
                }
                return false;
            }


            function FilterRestrictEnterKey(sender, args) {
                if ((args.get_keyCode() == 10) || (args.get_keyCode() == 13)) {
                    if (document.activeElement.className == "riTextBox riFocused riHover")
                        document.activeElement.blur();
                    if (document.activeElement.className == "riTextBox riFocused")
                        document.activeElement.blur();
                    if (document.activeElement.className == "rgFilterBox")
                        document.activeElement.control.get_element().blur();
                    args.set_cancel(true);
                }
            }



        </script>
    </telerik:RadScriptBlock>
    <div id="divCommissionGroups" runat="server">
        <table id="tblCommGrpPLans" runat="server">
            <tr>
                <td>
                    <table id="tblCommissionGroups" cellpadding="0" cellspacing="0" runat="server" width="100%"
                        style="table-layout: fixed;">
                        <tr>
                            <td style="vertical-align: top; width: 50px">
                                <table>
                                    <tr>
                                        <td valign="middle">
                                            <asp:ImageButton ID="imgFind" runat="server" Height="20px" Width="20px" ImageUrl="~/Picture/FindImage.jpg"
                                                ToolTip="Search Commission Groups" OnClientClick="return imgFind_OnClientClicked(this);" />
                                            <uc:SearchCommGroups ID="SearchCommGroups" runat="server" />
                                        </td>
                                        <td>
                                            <asp:ImageButton ID="imgAddNew" runat="server" Height="18px" Width="18px" ToolTip="Add New Commission Group"
                                                ImageUrl="~/Picture/AddRecord.gif" CommandName="InitInsert" OnClick="imgAddNew_OnClick"
                                                OnClientClick="return imgAddNew_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                    <tr>
                                        <td valign="middle">
                                            <asp:ImageButton ID="imgbtnAttach" runat="server" ToolTip="Attachment" ImageUrl="~/Picture/paper_clip.png"
                                                Width="18px" Height="18px" OnClientClick="return imgbtnAttach_OnClientClick(this);" />
                                        </td>
                                    </tr>
                                </table>
                            </td>
                            <td style="padding-left: 1%">
                                <table>
                                    <tr>
                                        <td>
                                            <telerik:RadGrid ID="rgCoomGrps" runat="server" AllowAutomaticDeletes="True" AllowAutomaticInserts="True"
                                                AllowAutomaticUpdates="True" AllowSorting="True" AutoGenerateColumns="False"
                                                DataSourceID="edsCommGrps" GridLines="None" Width="650px">
                                                <ValidationSettings CommandsToValidate="PerformInsert,Update" ValidationGroup="vgCommGroup"
                                                    EnableValidation="true" />
                                                <ClientSettings>
                                                    <ClientEvents OnCommand="rgCoomGrps_OnCommand" />
                                                </ClientSettings>
                                                <MasterTableView EditMode="InPlace" DataKeyNames="COMM_GRP_ID" DataSourceID="edsCommGrps"
                                                    CommandItemDisplay="None" Width="650px">
                                                    <NoRecordsTemplate>
                                                        <div align="left" style="width: 100%">
                                                            <uc:ucCommGroupForGrid ID="ucCommGroupForGrid" runat="server" />
                                                        </div>
                                                    </NoRecordsTemplate>
                                                    <Columns>
                                                        <telerik:GridEditCommandColumn ButtonType="ImageButton" InsertText="Save" UpdateText="Update"
                                                            CancelText="Cancel" UniqueName="EditCommandColumn" Display="false">
                                                            <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                        </telerik:GridEditCommandColumn>
                                                        <telerik:GridTemplateColumn DataField="NAME" UniqueName="NAME" HeaderText="Group Name"
                                                            HeaderStyle-Font-Bold="true">
                                                            <ItemTemplate>
                                                                <uc:ucCommGroupForGrid ID="ucCommGroupForGridEdit" runat="server" />
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbGrpName" runat="server" Style="text-transform: uppercase"
                                                                    Width="100%" TabIndex="1" MaxLength="60" Text='<%# Bind("NAME") %>'>
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfGrpName" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvGrpName" runat="server" ControlToValidate="rtbGrpName"
                                                                    Display="Dynamic" ErrorMessage="Please enter group name" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="300px" Wrap="false" />
                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="300px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="RECEIVABLE_TYPE" UniqueName="RECEIVABLE_TYPE"
                                                            HeaderText="Type" HeaderStyle-Font-Bold="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblRecType" runat="server" Text='<%# Eval("RECEIVABLE_TYPE") %>' SkinID="No Bold"></asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadComboBox ID="rcbType" runat="server" TabIndex="2" DataValueField="RECEIVABLE_TYPE"
                                                                    MarkFirstMatch="true" Filter="StartsWith" ChangeTextOnKeyBoardNavigation="true"
                                                                    OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" HighlightTemplatedItems="true"
                                                                    DataTextField="RECEIVABLE_TYPE" SelectedValue='<%#Bind("RECEIVABLE_TYPE") %>'
                                                                    Width="120px">
                                                                    <Items>
                                                                        <telerik:RadComboBoxItem Value="COMMISSION" Text="COMMISSION" Selected="true" />
                                                                        <telerik:RadComboBoxItem Value="BONUS" Text="BONUS" />
                                                                    </Items>
                                                                </telerik:RadComboBox>
                                                            </EditItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="200px" Wrap="false" />
                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="200px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridTemplateColumn DataField="STATE" UniqueName="STATE" HeaderText="State"
                                                            HeaderStyle-Font-Bold="true">
                                                            <ItemTemplate>
                                                                <asp:Label ID="lblState" runat="server" Text='<%# Eval("STATE") %>' SkinID="No Bold"></asp:Label>
                                                            </ItemTemplate>
                                                            <EditItemTemplate>
                                                                <telerik:RadTextBox ID="rtbState" runat="server" Width="50px" Style="text-transform: uppercase"
                                                                    MaxLength="2" Text='<%# Bind("STATE") %>' TabIndex="3">
                                                                </telerik:RadTextBox>
                                                                <asp:Label ID="lblrfState" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                                                <br />
                                                                <asp:RequiredFieldValidator ID="rfvState" runat="server" Display="Dynamic" ControlToValidate="rtbGrpName"
                                                                    ErrorMessage="Please enter State" ForeColor="Red" ValidationGroup="vgCommGroup"></asp:RequiredFieldValidator>
                                                            </EditItemTemplate>
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Left" Width="50px" Wrap="false" />
                                                            <HeaderStyle VerticalAlign="Top" HorizontalAlign="Center" Width="50px" />
                                                        </telerik:GridTemplateColumn>
                                                        <telerik:GridButtonColumn ButtonType="ImageButton" CommandName="Delete" ConfirmTextFields="NAME"
                                                            Text="Delete" UniqueName="DeleteColumn" ConfirmTextFormatString="Are you sure you want to delete this Commission Group - {0}?"
                                                            Display="false">
                                                            <HeaderStyle Wrap="false" />
                                                            <ItemStyle VerticalAlign="Top" HorizontalAlign="Center" Wrap="false" Width="50px" />
                                                        </telerik:GridButtonColumn>
                                                    </Columns>
                                                </MasterTableView>
                                            </telerik:RadGrid>
                                            <asp:EntityDataSource ID="edsCommGrps" runat="server" DefaultContainerName="CommissionEntities"
                                                EnableDelete="True" EnableFlattening="False" Where="it.COMM_GRP_ID=@COMM_GRP_ID"
                                                EnableInsert="True" EnableUpdate="True" EntitySetName="COMM_GROUPS">
                                                <WhereParameters>
                                                    <asp:ControlParameter Name="COMM_GRP_ID" ControlID="hfCommGrpID" Type="Int32" DefaultValue="0"
                                                        PropertyName="Value" />
                                                </WhereParameters>
                                            </asp:EntityDataSource>
                                        </td>
                                    </tr>
                                </table>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="3">
                                <telerik:RadGrid ID="rgPlans" runat="server" DataSourceID="edsCommPlans" AllowAutomaticDeletes="true"
                                    AllowAutomaticInserts="true" onkeyDown="CommGridKeyDown(this, event);" AllowAutomaticUpdates="true"
                                    HeaderStyle-Font-Bold="true" AllowFilteringByColumn="false" AllowSorting="true"
                                    Width="100%">
                                    <ValidationSettings ValidationGroup="VgCommPlans" />
                                    <ClientSettings>
                                        <ClientEvents OnGridCreated="rgPlans_OnGridCreated" OnCommand="rgPlans_OnCommand"
                                            OnRowSelected="rgPlans_OnRowSelected" OnRowClick="rgPlans_OnRowClick" />
                                        <Scrolling AllowScroll="true" UseStaticHeaders="true" SaveScrollPosition="true" FrozenColumnsCount="2" />
                                        <Selecting AllowRowSelect="true" />
                                    </ClientSettings>
                                    <MasterTableView AutoGenerateColumns="False" CommandItemDisplay="Top" DataKeyNames="COMM_PLN_ID,COMM_PLN_TYP_ID,CARRIER_PTY_ID"
                                        AllowMultiColumnSorting="true" DataSourceID="edsCommPlans" EditMode="InPlace"
                                        ClientDataKeyNames="COMM_PLN_ID,COMM_PLN_TYP_ID,COMM_PLAN_TYPES.COMM_PLN_TYP_CODE,POLICY_NUMBER,EFFECTIVE_DATE,RENEWAL_DATE,TERMINATION_DATE,PRODUCT_TYPE,GROUP_TYPE,PROJ_COMM_AMOUNT,PROJ_COMM_PERCENT,PROJ_HEADCOUNT,PROJ_PREMIUM_AMOUNT">
                                        <CommandItemSettings AddNewRecordText="Add Plans" />
                                        <CommandItemTemplate>
                                            <table id="tblCommGrpTmplte" runat="server" width="100%">
                                                <tr>
                                                    <td style="width: 20px;">
                                                        <asp:ImageButton ID="AddNewRecordButton" runat="server" ImageUrl="~/Picture/AddRecord.gif"
                                                            ToolTip="Add Plans" CommandName="InitInsert" OnClientClick="return AddPlanAddNewRcrdBn_OnClientClick(this);" />
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkPlanCmdItmTxt" CommandName="InitInsert" runat="server" Text="Add Plans"
                                                            OnClientClick="return AddPlanAddNewRcrdBn_OnClientClick(this);" SkinID="NoBold"></asp:LinkButton>
                                                    </td>
                                                    <td style="white-space: nowrap;">
                                                        <asp:LinkButton ID="lnkPlnF8Option" runat="server" Text="Get Plans(F8)" CommandName="FilterF8Option"
                                                            OnClientClick="return lnkPlnF8Option_OnClientClick(this);"></asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 70px;">
                                                        <asp:LinkButton ID="lnkPlanClearFilter" runat="server" Text="Clear Filter" CommandName="ClearFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td align="right" style="white-space: nowrap; width: 63px;">
                                                        <asp:LinkButton ID="lnkPlanShowFilter" runat="server" Text="Show Filter" CommandName="ShowFilter">
                                                        </asp:LinkButton>
                                                    </td>
                                                    <td id="tdHotKeys" align="right" runat="server" style="white-space: nowrap; width: 15px">
                                                        <asp:ImageButton ID="imgHotKeys" runat="server" OnClientClick="return false" OnMouseOver="return imgHotKeys_OnMouseOver(this);"
                                                            ImageUrl="~/Picture/HotKeys.png" Height="18px" Width="18px" />
                                                    </td>
                                                    <td align="right" width="20px" style="white-space: nowrap;">
                                                        <asp:ImageButton ID="imgRefresh" runat="server" ImageUrl="~/Picture/Refresh.png"
                                                            Width="18px" Height="18px" ToolTip="Refresh" CommandName="RebindGrid" />
                                                    </td>
                                                </tr>
                                            </table>
                                        </CommandItemTemplate>
                                        <Columns>
                                            <telerik:GridEditCommandColumn ButtonType="ImageButton" FilterControlAltText="Filter CommPlanEditCmdClmn column"
                                                UniqueName="CommPlanEditCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                            </telerik:GridEditCommandColumn>
                                            <telerik:GridTemplateColumn DataField="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE" FilterControlAltText="Filter COMM_PLAN_TYPES.COMM_PLN_TYP_CODE column"
                                                HeaderText="Plan Type" AutoPostBackOnFilter="false" SortExpression="COMM_PLAN_TYPES.COMM_PLN_TYP_CODE"
                                                UniqueName="COMM_PLAN_TYPES.COMM_PLAN_TYP_CODE" CurrentFilterFunction="StartsWith"
                                                FilterControlWidth="170px">
                                                <InsertItemTemplate>
                                                    <telerik:RadComboBox ID="rcbCommPlnTypes" runat="server" DataTextField="comm_pln_typ_code"
                                                        OnClientItemsRequesting="rcbCommPlnTypes_OnClientItemsRequesting" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="comm_pln_typ_id"
                                                        HighlightTemplatedItems="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        Filter="StartsWith" MarkFirstMatch="true" AppendDataBoundItems="true" Width="80%"
                                                        SelectedValue='<%# Bind("COMM_PLN_TYP_ID") %>' DropDownWidth="400px" EmptyMessage="select"
                                                        OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" AllowCustomText="true"
                                                        TabIndex="11" onkeydown="return rcbCommPlnTypes_OnkeyDown(this, event);" EnableTextSelection="true">
                                                        <WebServiceSettings Path="CommissionGroups.aspx" Method="GetCommPlnTypes" />
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" width="100px">
                                                                        <asp:Label ID="lblHdrCode" runat="server" Text="Plan Type"></asp:Label>
                                                                    </td>
                                                                    <td align="left" width="300px">
                                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" width="100px">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" width="300px">
                                                            #= Attributes.comm_pln_typ_desc #
                                                        </td>
                                                    </tr>
                                                </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfInsPlanType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvInsPlanType" runat="server" ControlToValidate="rcbCommPlnTypes"
                                                        Display="Dynamic" ErrorMessage="Please select Plan Type" ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </InsertItemTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbCommPlnTypes" runat="server" DataTextField="comm_pln_typ_code"
                                                        OnClientItemsRequesting="rcbCommPlnTypes_OnClientItemsRequesting" AutoPostBack="false"
                                                        EnableLoadOnDemand="true" ChangeTextOnKeyBoardNavigation="true" DataValueField="comm_pln_typ_id"
                                                        HighlightTemplatedItems="true" OnClientItemsRequested="rcb_OnClientItemsRequested"
                                                        Filter="StartsWith" MarkFirstMatch="true" AppendDataBoundItems="true" Width="80%"
                                                        DropDownWidth="400px" EmptyMessage="select" OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing"
                                                        AllowCustomText="true" TabIndex="11" Text='<%# Eval("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE") %>'
                                                        onkeydown="return rcbCommPlnTypes_OnkeyDown(this, event);">
                                                        <WebServiceSettings Path="CommissionGroups.aspx" Method="GetCommPlnTypes" />
                                                        <HeaderTemplate>
                                                            <table>
                                                                <tr>
                                                                    <td align="left" width="100px">
                                                                        <asp:Label ID="lblHdrCode" runat="server" Text="Plan Type"></asp:Label>
                                                                    </td>
                                                                    <td align="left" width="300px">
                                                                        <asp:Label ID="lblHdrDesc" runat="server" Text="Description"></asp:Label>
                                                                    </td>
                                                                </tr>
                                                            </table>
                                                        </HeaderTemplate>
                                                        <ClientItemTemplate>
                                                <table>
                                                    <tr>
                                                        <td align="left" width="100px">
                                                            #= Text #
                                                        </td>
                                                        <td align="left" width="300px">
                                                            #= Attributes.comm_pln_typ_desc #
                                                        </td>
                                                    </tr>
                                                </table>
                                                        </ClientItemTemplate>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfPlanType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPlanType" runat="server" ControlToValidate="rcbCommPlnTypes"
                                                        Display="Dynamic" ErrorMessage="Please select Plan Type" ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblCommPlanType" runat="server" Text='<%# Eval("COMM_PLAN_TYPES.COMM_PLN_TYP_CODE") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="250px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="250px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="POLICY_NUMBER" FilterControlAltText="Filter POLICY_NUMBER column"
                                                HeaderText="Policy Number" SortExpression="POLICY_NUMBER" UniqueName="POLICY_NUMBER"
                                                FilterControlWidth="190px" CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                <EditItemTemplate>
                                                    <telerik:RadTextBox ID="rtbPolicyNo" runat="server" MaxLength="20" TabIndex="12"
                                                        Width="240px" ClientEvents-OnKeyPress="RestrictEnterKey" Text='<%# Bind("POLICY_NUMBER") %>'
                                                        OnKeyDown="return rtbPolicyNo_OnKeyDown(this,event)">
                                                    </telerik:RadTextBox>
                                                    <asp:Label ID="lblrfPolicyNo" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvPolicyNo" runat="server" ControlToValidate="rtbPolicyNo"
                                                        Display="Dynamic" ErrorMessage="Please enter Policy Number" ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblPolicyNo" runat="server" Text='<%# Eval("POLICY_NUMBER") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="270px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Wrap="False" Width="270px" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="EFFECTIVE_DATE" DataType="System.DateTime"
                                                AllowFiltering="true" FilterControlAltText="Filter EFFECTIVE_DATE column" HeaderText="Eff Date"
                                                SortExpression="EFFECTIVE_DATE" UniqueName="EFFECTIVE_DATE" FilterControlWidth="80px"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpEffDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("EFFECTIVE_DATE") %>'
                                                        MinDate="1800-01-01" MaxDate="3000-01-01" AutoPostBack="false">
                                                        <DateInput ID="diEffDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="13" onkeydown="return rdpEffDate_OnKeyDown(this,event)"
                                                            ClientEvents-OnKeyPress="RestrictEnterKey" AutoPostBack="false">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblrfEffDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvEffDate" runat="server" ControlToValidate="rdpEffDate"
                                                        Display="Dynamic" ErrorMessage="Please enter Effective <br/> Date" ForeColor="Red"
                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblEffDate" runat="server" Text='<%# Eval("EFFECTIVE_DATE", "{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpFilterEffDate" runat="server" Width="80px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false" AutoPostBack="false">
                                                        <DateInput ID="dirdpFiltEffDate" runat="server" AutoPostBack="false" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpFiltEffDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <telerik:RadScriptBlock ID="rsbFiltEffdate" runat="server">
                                                        <script type="text/javascript">
                                                            function rdpFiltEffDate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                    tableView.filter("EFFECTIVE_DATE", date, "EqualTo");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                    tableView.filter("EFFECTIVE_DATE", date, "NoFilter");
                                                                }
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="RENEWAL_DATE" DataType="System.DateTime" FilterControlAltText="Filter RENEWAL_DATE column"
                                                HeaderText="Renew Date" SortExpression="RENEWAL_DATE" UniqueName="RENEWAL_DATE"
                                                FilterControlWidth="80px" CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpRenewDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("RENEWAL_DATE") %>'
                                                        MinDate="1800-01-01" MaxDate="3000-01-01">
                                                        <DateInput ID="diRenewDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="14"
                                                            OnKeyDown="return rdpRenewalDate_OnKeyDown(this,event)" ClientEvents-OnKeyPress="RestrictEnterKey">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <asp:Label ID="lblrffRenewDate" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvRenwDate" runat="server" ControlToValidate="rdpRenewDate"
                                                        Display="Dynamic" ErrorMessage="Please enter Renew <br/> Date" ForeColor="Red"
                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpFiltRenewDate" runat="server" Width="80px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false" AutoPostBack="false">
                                                        <DateInput ID="dirdpFiltRenewDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            ClientEvents-OnBlur="rdpFiltRenewDate_OnBlur" AutoPostBack="false">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <telerik:RadScriptBlock ID="rsbFiltRenewdate" runat="server">
                                                        <script type="text/javascript">
                                                            function rdpFiltRenewDate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                    tableView.filter("RENEWAL_DATE", date, "EqualTo");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                    tableView.filter("RENEWAL_DATE", date, "NoFilter");
                                                                }
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblRenewDate" runat="server" Text='<%# Eval("RENEWAL_DATE", "{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="TERMINATION_DATE" DataType="System.DateTime"
                                                FilterControlAltText="Filter TERMINATION_DATE column" HeaderText="Term Date"
                                                SortExpression="TERMINATION_DATE" UniqueName="TERMINATION_DATE" FilterControlWidth="85px"
                                                CurrentFilterFunction="EqualTo" AutoPostBackOnFilter="false">
                                                <EditItemTemplate>
                                                    <telerik:RadDatePicker ID="rdpTermDate" runat="server" Width="100px" DbSelectedDate='<%# Bind("TERMINATION_DATE") %>'
                                                        MinDate="1800-01-01" MaxDate="3000-01-01">
                                                        <DateInput ID="diTermDate" runat="server" DateFormat="MM-dd-yyyy" TabIndex="15" ClientEvents-OnKeyPress="RestrictEnterKey"
                                                            OnKeyDown="return rdpTermDate_OnKeyDown(this,event)">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <br />
                                                    <asp:CompareValidator ID="cvTermDate" runat="server" Type="Date" ControlToValidate="rdpTermDate"
                                                        ControlToCompare="rdpEffDate" ValidationGroup="VgCommPlans" Operator="GreaterThan"
                                                        ErrorMessage="Term Date should be <br/> greater than Eff Date" Font-Names="Segoe UI"
                                                        Display="Dynamic" Font-Bold="false" Font-Size="10pt" ForeColor="Red">
                                                    </asp:CompareValidator>
                                                </EditItemTemplate>
                                                <FilterTemplate>
                                                    <telerik:RadDatePicker ID="rdpFiltTermDate" runat="server" Width="80px" DateInput-DateFormat="MM-dd-yyyy"
                                                        DatePopupButton-Visible="false" AutoPostBack="false">
                                                        <DateInput ID="dirdpFiltTermDate" runat="server" ClientEvents-OnKeyPress="FilterRestrictEnterKey"
                                                            AutoPostBack="false" ClientEvents-OnBlur="rdpFiltTermDate_OnBlur">
                                                        </DateInput>
                                                    </telerik:RadDatePicker>
                                                    <telerik:RadScriptBlock ID="rsbFiltTermdate" runat="server">
                                                        <script type="text/javascript">
                                                            function rdpFiltTermDate_OnBlur(sender, args) {
                                                                if (sender.get_value() != "") {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate().format("MM-dd-yyyy");
                                                                    tableView.filter("TERMINATION_DATE", date, "EqualTo");
                                                                }
                                                                else {
                                                                    var tableView = $find("<%# TryCast(Container,GridItem).OwnerTableView.ClientID %>");
                                                                    var date = sender.get_selectedDate();
                                                                    tableView.filter("TERMINATION_DATE", date, "NoFilter");
                                                                }
                                                            }
                                                        </script>
                                                    </telerik:RadScriptBlock>
                                                </FilterTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblTermDate" runat="server" Text='<%# Eval("TERMINATION_DATE", "{0:MM-dd-yyyy}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PRODUCT_TYPE" FilterControlAltText="Filter PRODUCT_TYPE column"
                                                HeaderText="Product Type" SortExpression="PRODUCT_TYPE" UniqueName="PRODUCT_TYPE"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFilProdType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("PRODUCT_TYPE").CurrentFilterValue %>'
                                                        Width="100px" OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" Filter="StartsWith"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" />
                                                            <telerik:RadComboBoxItem Text="NEW_CLIENT" Value="NEW_CLIENT" />
                                                            <telerik:RadComboBoxItem Text="NEW_PRODUCT" Value="NEW_PRODUCT" />
                                                            <telerik:RadComboBoxItem Text="TRANSFER" Value="TRANSFER" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbProdType" runat="server" Width="100px" DataTextField="PRODUCT_TYPE"
                                                        OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" Filter="StartsWith"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true" TabIndex="16" DataValueField="PRODUCT_TYPE"
                                                        SelectedValue='<%#Bind("PRODUCT_TYPE") %>' OnKeyDown="return ProductType_OnKeyDown(this,event)">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="NEW_CLIENT" Value="NEW_CLIENT" />
                                                            <telerik:RadComboBoxItem Text="NEW_PRODUCT" Value="NEW_PRODUCT" />
                                                            <telerik:RadComboBoxItem Text="TRANSFER" Value="TRANSFER" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfProdType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvProdType" runat="server" ControlToValidate="rcbProdType"
                                                        Display="Dynamic" ErrorMessage="Please select Product Type" ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProdType" runat="server" Text='<%# Eval("PRODUCT_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="GROUP_TYPE" FilterControlAltText="Filter GROUP_TYPE column"
                                                HeaderText="Group Type" SortExpression="GROUP_TYPE" UniqueName="GROUP_TYPE" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="false">
                                                <FilterTemplate>
                                                    <telerik:RadComboBox ID="rcbFilGrpType" runat="server" SelectedValue='<%# TryCast(Container,GridItem).OwnerTableView.GetColumn("GROUP_TYPE").CurrentFilterValue %>'
                                                        Width="100px" OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" Filter="StartsWith"
                                                        MarkFirstMatch="true" ChangeTextOnKeyBoardNavigation="true">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="All" Value="All" />
                                                            <telerik:RadComboBoxItem Text="SMALL" Value="SMALL" />
                                                            <telerik:RadComboBoxItem Text="LARGE" Value="LARGE" />
                                                            <telerik:RadComboBoxItem Text="INDIVIDUAL" Value="INDIVIDUAL" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                </FilterTemplate>
                                                <EditItemTemplate>
                                                    <telerik:RadComboBox ID="rcbGrpType" runat="server" Width="100px" DataTextField="GROUP_TYPE"
                                                        OnClientKeyPressing="rcbCommPlnTypes_OnClientKeyPressing" TabIndex="17" Filter="StartsWith"
                                                        ChangeTextOnKeyBoardNavigation="true" MarkFirstMatch="true" DataValueField="GROUP_TYPE"
                                                        SelectedValue='<%#Bind("GROUP_TYPE") %>' OnKeyDown="return GroupType_OnKeyDown(this,event)">
                                                        <Items>
                                                            <telerik:RadComboBoxItem Text="SMALL" Value="SMALL" />
                                                            <telerik:RadComboBoxItem Text="LARGE" Value="LARGE" />
                                                            <telerik:RadComboBoxItem Text="INDIVIDUAL" Value="INDIVIDUAL" />
                                                        </Items>
                                                    </telerik:RadComboBox>
                                                    <asp:Label ID="lblrfGrpType" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvGrpType" runat="server" ControlToValidate="rcbGrpType"
                                                        Display="Dynamic" ErrorMessage="Please select Group Type" ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblGrpType" runat="server" Text='<%# Eval("GROUP_TYPE") %>' SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="150px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Left" VerticalAlign="Top" Width="150px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PROJ_PREMIUM_AMOUNT" DataType="System.Decimal"
                                                FilterControlAltText="Filter PROJ_PREMIUM_AMOUNT column" HeaderText="Proj Premium Amt"
                                                FilterControlWidth="80px" SortExpression="PROJ_PREMIUM_AMOUNT" UniqueName="PROJ_PREMIUM_AMOUNT"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbProjPreAmnt" runat="server" MaxLength="12" TabIndex="18"
                                                        Width="70px" Text='<%# Bind("PROJ_PREMIUM_AMOUNT") %>' NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" Style="text-align: right" OnKeyDown="return rntbProjPreAmnt_OnKeyDown(this,event)">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfProjPreAmnt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvProjPreAmnt" runat="server" ControlToValidate="rntbProjPreAmnt"
                                                        Display="Dynamic" ErrorMessage="Please enter Project <br/> Premium Amt" ForeColor="Red"
                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProjPreAmnt" runat="server" Text='<%# Eval("PROJ_PREMIUM_AMOUNT", "{0:n2}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PROJ_HEADCOUNT" DataType="System.Int16" FilterControlAltText="Filter PROJ_HEADCOUNT column"
                                                HeaderText="Proj HeadCount" SortExpression="PROJ_HEADCOUNT" UniqueName="PROJ_HEADCOUNT"
                                                CurrentFilterFunction="StartsWith" AutoPostBackOnFilter="false" FilterControlWidth="80px">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbProjHeadCount" runat="server" MaxLength="5" TabIndex="19"
                                                        Width="70px" Text='<%# Bind("PROJ_HEADCOUNT") %>' NumberFormat-DecimalDigits="0"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" OnKeyDown="return rntbProjHeadCount_OnKeyDown(this,event)"
                                                        NumberFormat-GroupSeparator="" Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfProjHeadCount" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvProjHeadCount" runat="server" ControlToValidate="rntbProjHeadCount"
                                                        Display="Dynamic" ErrorMessage="Please enter Project <br/> HeadCount" ForeColor="Red"
                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProjHeadCount" runat="server" Text='<%# Eval("PROJ_HEADCOUNT") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PROJ_COMM_PERCENT" DataType="System.Decimal"
                                                FilterControlAltText="Filter PROJ_COMM_PERCENT column" HeaderText="Proj Comm %"
                                                SortExpression="PROJ_COMM_PERCENT" UniqueName="PROJ_COMM_PERCENT" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="false" FilterControlWidth="80px">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbProjCommPercent" runat="server" MaxLength="6"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" TabIndex="20" Width="70px" Text='<%# Bind("PROJ_COMM_PERCENT") %>'
                                                        NumberFormat-DecimalDigits="2" Style="text-align: right" OnKeyDown="return rntbProjCommPercent_OnKeyDown(this,event)">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfProjCommPercent" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvProjCommPercent" runat="server" ControlToValidate="rntbProjCommPercent"
                                                        Display="Dynamic" ErrorMessage="Please enter Proj <br/> Comm %" ForeColor="Red"
                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                    <asp:RangeValidator ID="rvProjCommPercent" runat="server" ControlToValidate="rntbProjCommPercent"
                                                        Type="Double" Display="Dynamic" MinimumValue="0.00" MaximumValue="100" ErrorMessage="Proj Comm % should be 0.00 to 100"
                                                        ForeColor="Red" ValidationGroup="VgCommPlans"></asp:RangeValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProjCommPer" runat="server" Text='<%# Eval("PROJ_COMM_PERCENT", "{0:n2}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridTemplateColumn DataField="PROJ_COMM_AMOUNT" DataType="System.Decimal"
                                                FilterControlAltText="Filter PROJ_COMM_AMOUNT column" HeaderText="Proj Comm Amount"
                                                SortExpression="PROJ_COMM_AMOUNT" UniqueName="PROJ_COMM_AMOUNT" CurrentFilterFunction="StartsWith"
                                                AutoPostBackOnFilter="false" FilterControlWidth="80px">
                                                <EditItemTemplate>
                                                    <telerik:RadNumericTextBox ID="rntbProjCommAmnt" runat="server" MaxLength="12" TabIndex="21"
                                                        Width="70px" Text='<%# Bind("PROJ_COMM_AMOUNT") %>' NumberFormat-DecimalDigits="2"
                                                        ClientEvents-OnKeyPress="RestrictEnterKey" OnKeyDown="return rntbProjCommAmnt_OnKeyDown(this,event)"
                                                        Style="text-align: right">
                                                    </telerik:RadNumericTextBox>
                                                    <asp:Label ID="lblrfProjCommAmnt" runat="server" ForeColor="Red" Text="*"></asp:Label>
                                                    <br />
                                                    <asp:RequiredFieldValidator ID="rfvProjCommAmnt" runat="server" ControlToValidate="rntbProjCommAmnt"
                                                        Display="Dynamic" ErrorMessage="Please enter Proj <br/> Comm Amount" ForeColor="Red"
                                                        ValidationGroup="VgCommPlans"></asp:RequiredFieldValidator>
                                                </EditItemTemplate>
                                                <ItemTemplate>
                                                    <asp:Label ID="lblProjCommAmnt" runat="server" Text='<%# Eval("PROJ_COMM_AMOUNT", "{0:n2}") %>'
                                                        SkinID="NoBold"></asp:Label>
                                                </ItemTemplate>
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="130px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Right" VerticalAlign="Top" Width="130px" Wrap="false" />
                                            </telerik:GridTemplateColumn>
                                            <telerik:GridButtonColumn ButtonType="ImageButton" FilterControlAltText="Filter CommDelCmdClmn column"
                                                CommandName="Delete" UniqueName="CommDelCmdClmn">
                                                <HeaderStyle HorizontalAlign="Center" VerticalAlign="Top" Width="50px" Wrap="false" />
                                                <ItemStyle HorizontalAlign="Center" VerticalAlign="Top" Wrap="False" Width="50px" />
                                            </telerik:GridButtonColumn>
                                        </Columns>
                                    </MasterTableView>
                                </telerik:RadGrid>
                                <asp:EntityDataSource ID="edsCommPlans" runat="server" DefaultContainerName="CommissionEntities"
                                    EnableDelete="True" EnableFlattening="False" OrderBy="it.TERMINATION_DATE DESC, it.EFFECTIVE_DATE DESC, it.COMM_PLAN_TYPES.COMM_PLN_TYP_CODE "
                                    EnableInsert="True" EnableUpdate="True" EntitySetName="COMM_PLANS" Include="COMM_PLAN_TYPES">
                                </asp:EntityDataSource>
                                <telerik:RadButton ID="rbF4Option" runat="server" Style="display: none">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbF6Option" runat="server" Style="display: none">
                                </telerik:RadButton>
                                <telerik:RadButton ID="rbF8Option" runat="server" Style="display: none">
                                </telerik:RadButton>
                            </td>
                        </tr>
                        <tr>
                            <td colspan="3">
                                <asp:HiddenField ID="hfCommGrpID" runat="server" />
                                <asp:HiddenField ID="hfEcsGrpID" runat="server" />
                                <asp:HiddenField ID="hfECSGrpNum" runat="server" />
                                <asp:HiddenField ID="hfECSGrpName" runat="server" />
                                <asp:HiddenField ID="hfCommgrpName" runat="server" />
                                <asp:HiddenField ID="hfCommID" runat="server" />
                                <asp:HiddenField ID="hfCarId" runat="server" />
                                <asp:HiddenField ID="hfCarAgency" runat="server" />
                                <asp:HiddenField ID="hfCarAgent" runat="server" />
                                <asp:HiddenField ID="hfRegAgent" runat="server" />
                                <asp:HiddenField ID="hfReffBy" runat="server" />
                                <asp:HiddenField ID="hfAssign" runat="server" />
                                <asp:HiddenField ID="hfRowSelect" runat="server" />
                                <asp:HiddenField ID="hfInitInsert" runat="server" />
                                <asp:HiddenField ID="hfFilterdate" runat="server" />
                                <asp:Button ID="btnselect" runat="server" Style="display: none" />
                                <asp:HiddenField ID="hfCommPlnId" runat="server" />
                            </td>
                        </tr>
                    </table>
                    <table id="tblCommissionId" runat="server">
                        <tr>
                            <td style="width: 120px">
                                <asp:Label ID="lblCarrier" runat="server" Text="Carrier"></asp:Label>
                            </td>
                            <td id="tdNumCarrier" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumCarrier" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td id="tdCarrier" runat="server">
                                <uc:ucParties ID="ucParCarrier" runat="server" />
                                <asp:Label ID="lblrfCarr" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:TextBox ID="txtCarrierHidden" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                <asp:CustomValidator ID="cvCarrier" runat="server" ControlToValidate="txtCarrierHidden"
                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="<br/>Please select carrier"
                                    ValidationGroup="VgCommPlans" ClientValidationFunction="cvCarrier_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td style="width: 300px">
                                <telerik:RadTextBox ID="rtbCarrier" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblAgency" runat="server" Text="Agency"></asp:Label>
                            </td>
                            <td id="tdNumAgency" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumAgency" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td id="tdAgency" runat="server">
                                <uc:ucParties ID="ucParAgency" runat="server" />
                                <asp:Label ID="lblrfAgency" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:TextBox ID="txtCarrAgency" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                <asp:CustomValidator ID="cvAgency" runat="server" ControlToValidate="txtCarrAgency"
                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="<br/>Please select agency"
                                    ValidationGroup="VgCommPlans" ClientValidationFunction="cvAgency_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td style="width: 300px">
                                <telerik:RadTextBox ID="rtbAgency" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblAgent" runat="server" Text="Agent"></asp:Label>
                            </td>
                            <td id="tdNumAgent" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumAgent" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td id="tdAgent" runat="server">
                                <uc:ucParties ID="ucParAgent" runat="server" />
                                <asp:Label ID="lblrfAgent" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:TextBox ID="txtCarrAgent" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                <asp:CustomValidator ID="cvAgent" runat="server" ControlToValidate="txtCarrAgency"
                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="<br/>Please select agent"
                                    ValidationGroup="VgCommPlans" ClientValidationFunction="cvAgent_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td style="width: 300px">
                                <telerik:RadTextBox ID="rtbAgent" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblRegAgent" runat="server" Text="Registered Agent"></asp:Label>
                            </td>
                            <td id="tdNumRegAgent" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumRegAgent" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td id="tdRegAgent" runat="server">
                                <uc:ucParties ID="ucParRegAgent" runat="server" />
                                <asp:Label ID="lblrfRegAgent" runat="server" Text="*" ForeColor="Red"></asp:Label>
                                <asp:TextBox ID="txtRegAgent" runat="server" Height="0px" Width="0px" Style="display: none;"></asp:TextBox>
                                <asp:CustomValidator ID="cvRegAgent" runat="server" ControlToValidate="txtRegAgent"
                                    Font-Size="12px" Display="Dynamic" ForeColor="Red" ValidateEmptyText="true" ErrorMessage="<br/>Please select registered agent"
                                    ValidationGroup="VgCommPlans" ClientValidationFunction="cvRegAgent_ClientValidationFunction"></asp:CustomValidator>
                            </td>
                            <td style="width: 300px">
                                <telerik:RadTextBox ID="rtbRegAgent" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                        <tr>
                            <td>
                                <asp:Label ID="lblRefBy" runat="server" Text="Referred by"></asp:Label>
                            </td>
                            <td id="tdNumRefBy" runat="server" style="width: 300px">
                                <telerik:RadTextBox ID="rtbNumRefBy" runat="server" ReadOnly="true" Width="100%"
                                    ClientEvents-OnKeyPress="RestrictEnterKey" onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                            <td id="tdRefBy" runat="server">
                                <uc:ucParties ID="ucParRefBy" runat="server" />
                            </td>
                            <td style="width: 300px">
                                <telerik:RadTextBox ID="rtbRefBy" runat="server" ReadOnly="true" Width="100%" ClientEvents-OnKeyPress="RestrictEnterKey"
                                    onkeydown="PreventBackSpaceTemp(this, event);">
                                </telerik:RadTextBox>
                            </td>
                        </tr>
                    </table>
                </td>
            </tr>
        </table>
    </div>
    <%--<asp:Button ID="btnAttachment" runat="server" Style="display: none" />--%>
    <div id="divHotKeys" runat="server">
        <uc:ucHotKeys ID="ucHotKeys" runat="server" />
    </div>
    <div id="divAttachment" runat="server">
        <uc:ucClientAttachments ID="ucClientAttachments" runat="server" />
    </div>
    </form>
</body>
</html>
